using Microsoft.EntityFrameworkCore;
using TalentSphereAPI.Data;
using TalentSphereAPI.Models;

namespace TalentSphereAPI.Services
{
    public class EmployeeAttendanceBackgroundService : BackgroundService
    {
        private readonly IServiceScopeFactory _scopeFactory;
        private readonly ILogger<EmployeeAttendanceBackgroundService> _logger;

        // 6:15 PM
        private static readonly TimeSpan LateCheckoutTime =
            new TimeSpan(18, 15, 0);

        // Check every minute
        private static readonly TimeSpan Interval = TimeSpan.FromMinutes(1);

        public EmployeeAttendanceBackgroundService(
            IServiceScopeFactory scopeFactory,
            ILogger<EmployeeAttendanceBackgroundService> logger)
        {
            _scopeFactory = scopeFactory;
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
                    await ProcessLateCheckoutsAsync(
                        stoppingToken);
                    transientFailures = 0;
                }
                catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
                {
                    break;
                }
                catch (Exception ex) when (BackgroundJobErrors.IsSchemaError(ex))
                {
                    _logger.LogCritical(ex,
                        "{Job} stopped: the database schema does not match this backend build ({DbError}). " +
                        "Apply the pending database update, then restart the backend.",
                        nameof(EmployeeAttendanceBackgroundService), BackgroundJobErrors.Describe(ex));
                    return;
                }
                catch (Exception ex)
                {
                    // Re-running is safe: records already flagged as late checkout are skipped.
                    transientFailures = BackgroundJobErrors.IsTransient(ex) ? transientFailures + 1 : 0;
                    _logger.LogError(ex,
                        "{Job} run failed ({DbError}); transient failures in a row: {Failures}. It will retry.",
                        nameof(EmployeeAttendanceBackgroundService), BackgroundJobErrors.Describe(ex), transientFailures);
                }

                if (!await BackgroundJobErrors.DelayAsync(
                        BackgroundJobErrors.NextDelay(Interval, transientFailures), stoppingToken))
                {
                    break;
                }
            }
        }

        private async Task ProcessLateCheckoutsAsync(
            CancellationToken cancellationToken)
        {
            using var scope =
                _scopeFactory.CreateScope();

            var context =
                scope.ServiceProvider
                    .GetRequiredService<ApplicationDbContext>();

            var dateTimeService =
                scope.ServiceProvider
                    .GetRequiredService<DateTimeService>();

            var now =
                dateTimeService.Now();

            // --------------------------------------------------------
            // Do not process before 6:15 PM
            // --------------------------------------------------------

            if (now.TimeOfDay <= LateCheckoutTime)
            {
                return;
            }

            var today =
                DateOnly.FromDateTime(now);

            // --------------------------------------------------------
            // Find employees who:
            //
            // 1. Checked in today
            // 2. Have not checked out
            // 3. Are not already marked LateCheckout
            // 4. Are not on leave
            // --------------------------------------------------------

            var attendanceRecords =
                await context.EmployeeAttendances
                    .Where(x =>
                        x.AttendanceDate == today &&
                        x.CheckIn.HasValue &&
                        !x.CheckOut.HasValue &&
                        !x.IsLateCheckout &&
                        x.Status != EmployeeAttendanceStatus.OnLeave.ToString() &&
                        x.Status != "ON_LEAVE" &&
                        !x.IsDeleted)
                    .ToListAsync(cancellationToken);

            if (!attendanceRecords.Any())
            {
                return;
            }

            foreach (var attendance in attendanceRecords)
            {
                // HRMS Phase 0 (B10): only the flag and a remark. The attendance status (PRESENT, LATE, ...)
                // is no longer overwritten with "LateCheckout", which made present days vanish from counts.
                attendance.IsLateCheckout = true;

                // ----------------------------------------------------
                // Preserve existing remarks
                // ----------------------------------------------------

                var lateCheckoutRemark =
                    "Late checkout: employee did not check out by 6:15 PM.";

                if (string.IsNullOrWhiteSpace(
                    attendance.Remarks))
                {
                    attendance.Remarks =
                        lateCheckoutRemark;
                }
                else if (!attendance.Remarks.Contains(
                    "Late checkout",
                    StringComparison.OrdinalIgnoreCase))
                {
                    attendance.Remarks +=
                        " " +
                        lateCheckoutRemark;
                }

                context.EmployeeAttendances.Update(attendance);
            }

            await context.SaveChangesAsync(
                cancellationToken);
        }
    }
}