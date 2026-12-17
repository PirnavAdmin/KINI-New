using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using TalentSphereAPI.Data;

namespace TalentSphereAPI.Services
{
    public class ClassReminderBackgroundService : BackgroundService
    {
        private static readonly TimeSpan Interval = TimeSpan.FromMinutes(1);

        private readonly IServiceScopeFactory _serviceScopeFactory;
        private readonly DateTimeService _dateTimeService;
        private readonly ILogger<ClassReminderBackgroundService> _logger;

        public ClassReminderBackgroundService(
            IServiceScopeFactory serviceScopeFactory,
            DateTimeService dateTimeService,
            ILogger<ClassReminderBackgroundService> logger)
        {
            _serviceScopeFactory = serviceScopeFactory;
            _dateTimeService = dateTimeService;
            _logger = logger;
        }

        protected override async Task ExecuteAsync(
            CancellationToken stoppingToken)
        {
            var transientFailures = 0;

            while (!stoppingToken.IsCancellationRequested)
            {
                try
                {
                    await SendDueRemindersAsync(stoppingToken);
                    transientFailures = 0;
                }
                catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
                {
                    break;
                }
                catch (Exception ex) when (BackgroundJobErrors.IsSchemaError(ex))
                {
                    // Retrying cannot fix a missing table or column; stop this job (the API keeps running).
                    _logger.LogCritical(ex,
                        "{Job} stopped: the database schema does not match this backend build ({DbError}). " +
                        "Apply the pending database update, then restart the backend.",
                        nameof(ClassReminderBackgroundService), BackgroundJobErrors.Describe(ex));
                    return;
                }
                catch (Exception ex)
                {
                    transientFailures = BackgroundJobErrors.IsTransient(ex) ? transientFailures + 1 : 0;
                    _logger.LogError(ex,
                        "{Job} run failed ({DbError}); transient failures in a row: {Failures}. It will retry.",
                        nameof(ClassReminderBackgroundService), BackgroundJobErrors.Describe(ex), transientFailures);
                }

                if (!await BackgroundJobErrors.DelayAsync(
                        BackgroundJobErrors.NextDelay(Interval, transientFailures), stoppingToken))
                {
                    break;
                }
            }
        }

        private async Task SendDueRemindersAsync(CancellationToken stoppingToken)
        {
            using var scope =
                _serviceScopeFactory.CreateScope();

            var context =
                scope.ServiceProvider
                    .GetRequiredService<ApplicationDbContext>();

            var notificationService =
                scope.ServiceProvider
                    .GetRequiredService<INotificationService>();

            var now = _dateTimeService.Now();

            var reminderTime = now.AddMinutes(15);

            var liveClasses = await context.LiveClasses
                .Where(x =>
                    x.Status == "Scheduled" &&
                    !x.ReminderSent &&
                    x.ScheduledDate.Date == reminderTime.Date &&
                    x.StartTime.Hours == reminderTime.Hour &&
                    x.StartTime.Minutes == reminderTime.Minute)
                .ToListAsync(stoppingToken);

            foreach (var liveClass in liveClasses)
            {
                // Claim the reminder before sending it: if sending fails part-way, or the run is retried,
                // the class is never reminded twice (at most one reminder per class).
                var claimed = await context.LiveClasses
                    .Where(x => x.LiveClassId == liveClass.LiveClassId && !x.ReminderSent)
                    .ExecuteUpdateAsync(s => s.SetProperty(x => x.ReminderSent, true), stoppingToken);

                if (claimed == 0)
                {
                    continue;
                }

                try
                {
                    var studentIds = await context.Students
                        .Where(s => s.BatchId == liveClass.BatchId)
                        .Select(s => s.StudentId)
                        .ToListAsync(stoppingToken);

                    await notificationService.NotifyClassReminderAsync(
                        liveClass.MentorId,
                        liveClass.BatchId,
                        liveClass.LiveClassId,
                        liveClass.ClassTitle,
                        studentIds);
                }
                catch (Exception ex) when (ex is not OperationCanceledException && !BackgroundJobErrors.IsSchemaError(ex))
                {
                    // One class failing must not hold back the reminders of the other classes.
                    _logger.LogError(ex,
                        "{Job}: reminder for live class {LiveClassId} could not be delivered ({DbError}); it is not resent.",
                        nameof(ClassReminderBackgroundService), liveClass.LiveClassId, BackgroundJobErrors.Describe(ex));
                }
            }
        }
    }

    /// <summary>
    /// Shared failure handling for background jobs: tells permanent schema errors (missing table/column, which a
    /// retry cannot fix) from transient database errors (connection lost, timeout, deadlock), and computes bounded
    /// retry delays. Describes errors by type and MySQL error number only, never by data or connection details.
    /// </summary>
    public static class BackgroundJobErrors
    {
        private static readonly HashSet<MySqlErrorCode> SchemaErrors = new()
        {
            MySqlErrorCode.NoSuchTable,       // 1146 Table '...' doesn't exist
            MySqlErrorCode.BadFieldError,     // 1054 Unknown column '...'
            MySqlErrorCode.UnknownTable,      // 1109
            MySqlErrorCode.UnknownDatabase,   // 1049
        };

        private static readonly TimeSpan FirstRetry = TimeSpan.FromSeconds(5);

        public static bool IsSchemaError(Exception ex) =>
            Find<MySqlException>(ex) is { } m && SchemaErrors.Contains(m.ErrorCode);

        public static bool IsTransient(Exception ex)
        {
            if (Find<MySqlException>(ex) is { } m)
            {
                return m.IsTransient || m.ErrorCode == MySqlErrorCode.UnableToConnectToHost;
            }

            return Find<TimeoutException>(ex) != null;
        }

        /// <summary>Normal interval after a success or a non-transient failure; 5 s, 10 s, 20 s ... (never longer
        /// than the normal interval) after consecutive transient failures.</summary>
        public static TimeSpan NextDelay(TimeSpan interval, int transientFailures)
        {
            if (transientFailures <= 0)
            {
                return interval;
            }

            var backoff = FirstRetry * Math.Pow(2, Math.Min(transientFailures - 1, 10));
            return backoff < interval ? backoff : interval;
        }

        /// <summary>Waits; returns false (instead of throwing) when the application is shutting down.</summary>
        public static async Task<bool> DelayAsync(TimeSpan delay, CancellationToken stoppingToken)
        {
            try
            {
                await Task.Delay(delay, stoppingToken);
                return true;
            }
            catch (OperationCanceledException)
            {
                return false;
            }
        }

        /// <summary>Error type and MySQL error number. The server message is included only for schema errors
        /// (it then names just the missing table or column); other messages can quote row data.</summary>
        public static string Describe(Exception ex) =>
            Find<MySqlException>(ex) is { } m
                ? SchemaErrors.Contains(m.ErrorCode)
                    ? $"MySQL error {m.Number} ({m.ErrorCode}): {m.Message}"
                    : $"MySQL error {m.Number} ({m.ErrorCode})"
                : ex.GetType().Name;

        private static T? Find<T>(Exception? ex) where T : Exception
        {
            for (var depth = 0; ex != null && depth < 10; depth++)
            {
                if (ex is T match)
                {
                    return match;
                }

                if (ex is AggregateException agg && agg.InnerExceptions.Count > 0)
                {
                    foreach (var inner in agg.InnerExceptions)
                    {
                        if (Find<T>(inner) is { } found)
                        {
                            return found;
                        }
                    }
                }

                ex = ex.InnerException;
            }

            return null;
        }
    }
}
