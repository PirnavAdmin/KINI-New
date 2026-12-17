using FluentValidation;
using FluentValidation.AspNetCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using System.Text;
using System.Text.Json.Serialization;
using TalentSphereAPI.Authorization;
using TalentSphereAPI.Data;
using TalentSphereAPI.DTOs.Course;
using TalentSphereAPI.Hubs;
using TalentSphereAPI.Interfaces;
using TalentSphereAPI.Middleware;
using TalentSphereAPI.Models;
using TalentSphereAPI.Providers;
using TalentSphereAPI.Repositories;
using TalentSphereAPI.Repositories.Interfaces;
using TalentSphereAPI.Services;
using TalentSphereAPI.Services.Interfaces;
using TalentSphereAPI.Services.Tenancy;
using TalentSphereAPI.SignalR;
using TalentSphereAPI.Validators;
using TalentSphereAPI.Validators.LiveClass;

var builder = WebApplication.CreateBuilder(args);

#region Services



builder.Services.AddControllers(options =>
    {
        // Phase 3: central tenant check on tenant-owned route parameters.
        options.Filters.Add<TalentSphereAPI.Authorization.TenantRouteFilter>();
    // Phase 5: organization users only reach APIs of features their plan includes.
    options.Filters.Add<TalentSphereAPI.Services.Access.FeatureGateFilter>();
    })
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.Converters.Add(
            new JsonStringEnumConverter());

        options.JsonSerializerOptions.ReferenceHandler =
            ReferenceHandler.IgnoreCycles;
    });

// ============================================================
// LIVE CLASS RECORDING UPLOAD LIMIT
// Maximum recording size: 1 GB
// ============================================================

const long maxRecordingUploadSize = 1_073_741_824;

builder.WebHost.ConfigureKestrel(options =>
{
    options.Limits.MaxRequestBodySize =
        maxRecordingUploadSize;
});

builder.Services.Configure<
    Microsoft.AspNetCore.Http.Features.FormOptions>(
    options =>
    {
        options.MultipartBodyLengthLimit =
            maxRecordingUploadSize;
    });

builder.Services.AddFluentValidationAutoValidation();

builder.Services.AddValidatorsFromAssemblyContaining<CreateOrganizationDtoValidator>();
builder.Services.AddValidatorsFromAssemblyContaining<Program>();

builder.Services.AddEndpointsApiExplorer();

builder.Services.AddSwaggerGen(options =>
{
    options.CustomSchemaIds(type => type.FullName!.Replace("+", "."));

// ==========================================
// JWT Bearer Authentication
// ==========================================

options.AddSecurityDefinition(
        "Bearer",
        new OpenApiSecurityScheme
        {
            Name = "Authorization",
            Type = SecuritySchemeType.Http,
            Scheme = "bearer",
            BearerFormat = "JWT",

            In = ParameterLocation.Header,

            Description =
                "Enter your JWT token. Example: Bearer {your token}"
        });

    // ==========================================
    // Apply JWT authentication to Swagger APIs
    // ==========================================

    options.AddSecurityRequirement(
        new OpenApiSecurityRequirement
        {
            {
                new OpenApiSecurityScheme
                {
                    Reference =
                        new OpenApiReference
                        {
                            Type =
                                ReferenceType.SecurityScheme,

                            Id = "Bearer"
                        }
                },
                Array.Empty<string>()
            }
        });
});


builder.Services.Configure<EmailSettings>(
    builder.Configuration.GetSection("EmailSettings"));

builder.Services.AddScoped<IEmailService, EmailService>();

builder.Services.AddScoped<ISmsService, Msg91SmsService>();

// CORS

// CORS
// Origins come from configuration (Cors:AllowedOrigins, e.g. env var
// Cors__AllowedOrigins__0=http://localhost:5173). Without configuration the
// existing production origins are used, so current deployments are unchanged.
var allowedCorsOrigins =
    builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>()
        ?.Where(o => !string.IsNullOrWhiteSpace(o))
        .Select(o => o.Trim().TrimEnd('/'))
        .ToArray();

if (allowedCorsOrigins == null || allowedCorsOrigins.Length == 0)
{
    allowedCorsOrigins = new[]
    {
        "https://kiniedx.com",
        "https://www.kiniedx.com"
    };
}

Console.WriteLine($"CORS allowed origins: {string.Join(", ", allowedCorsOrigins)}");

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowReactApp", policy =>
    {
        policy
            .WithOrigins(allowedCorsOrigins)
            .AllowAnyHeader()
            .AllowAnyMethod()
            .AllowCredentials()
            // Phase 7I: lets the student app say why it was signed out (another device, idle, ended).
            .WithExposedHeaders("X-Session-Status", "X-Organization-Status",
                // Lets file downloads (course PDFs) save under the name the server gives them.
                "Content-Disposition");
    });
});

// Database

builder.Services.AddSingleton<TalentSphereAPI.Services.Access.UsageLimitInterceptor>();
builder.Services.AddDbContext<ApplicationDbContext>((sp, options) =>
    options.UseMySql(
        builder.Configuration.GetConnectionString("DefaultConnection"),
        ServerVersion.AutoDetect(
            builder.Configuration.GetConnectionString("DefaultConnection")
        ))
    // Phase 5: usage limits are checked on every save that creates limited records.
    .AddInterceptors(sp.GetRequiredService<TalentSphereAPI.Services.Access.UsageLimitInterceptor>()));
// Repositories

builder.Services.AddScoped<IAuthRepository, AuthRepository>();
builder.Services.AddScoped<IGetInTouchRepository, GetInTouchRepository>();
builder.Services.AddScoped<IAttendanceRepository, AttendanceRepository>();
builder.Services.AddScoped<IEmployeeAttendanceRepository, EmployeeAttendanceRepository>();
builder.Services.AddScoped<IStudentCourseRepository, StudentCourseRepository>();
builder.Services.AddScoped<IStudentSyllabusRepository,StudentSyllabusRepository>();
builder.Services.AddScoped<ICourseSyllabusRepository,CourseSyllabusRepository>();
builder.Services.AddScoped<IEmployeeRepository, EmployeeRepository>();
builder.Services.AddScoped<IEmployeeProfileRepository, EmployeeProfileRepository>();
builder.Services.AddScoped<IRegistrationRepository, RegistrationRepository>();







builder.Services.AddScoped<IDashboardRepository, DashboardRepository>();
builder.Services.AddScoped<ISuperAdminDashboardRepository,SuperAdminDashboardRepository>();

builder.Services.AddScoped<ISkillRepository, SkillRepository>();

builder.Services.AddScoped<IOrganizationRepository, OrganizationRepository>();

builder.Services.AddScoped<IBranchRepository, BranchRepository>();

builder.Services.AddScoped<IDepartmentRepository, DepartmentRepository>();

builder.Services.AddScoped<IPaymentRepository, PaymentRepository>();
builder.Services.AddScoped<IRecycleBinRepository, RecycleBinRepository>();

builder.Services.AddScoped<IInvoiceRepository, InvoiceRepository>();

builder.Services.AddScoped<ISuperAdminEmployeeRepository, SuperAdminEmployeeRepository>();
builder.Services.AddScoped<ILeaveRequestRepository, LeaveRequestRepository>();



builder.Services.AddScoped<ICourseRepository, CourseRepository>();

builder.Services.AddScoped<IAssessmentRepository, AssessmentRepository>();
builder.Services.AddScoped<IAssessmentQuestionRepository, AssessmentQuestionRepository>();
builder.Services.AddScoped<IStudentAssessmentRepository, StudentAssessmentRepository>();

builder.Services.AddScoped<IGoalRepository, GoalRepository>();

builder.Services.AddScoped<IStudentRepository, StudentRepository>();

builder.Services.AddScoped<ITeamRepository, TeamRepository>();

builder.Services.AddScoped<IReportsRepository, ReportsRepository>();

builder.Services.AddScoped<ISubscriptionRepository, SubscriptionRepository>();

builder.Services.AddScoped<IRoleRepository, RoleRepository>();

builder.Services.AddScoped<IRoleCompetencyRepository, RoleCompetencyRepository>();

builder.Services.AddScoped<ICompetencyRepository, CompetencyRepository>();
builder.Services.AddScoped<IMentorRepository, MentorRepository>();

builder.Services.AddScoped<ISuperAdminRepository, SuperAdminRepository>();
builder.Services.AddScoped<IBatchRepository, BatchRepository>();
builder.Services.AddScoped<INotificationRepository, NotificationRepository>();

builder.Services.AddScoped<ICalendarRepository, CalendarRepository>();
builder.Services.AddScoped<IMentorDashboardRepository, MentorDashboardRepository>();
builder.Services.AddScoped<IStudentBatchRepository, StudentBatchRepository>();







// Services

builder.Services.AddScoped<IJwtService, JwtService>();

builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddScoped<IPermissionRepository, PermissionRepository>();
builder.Services.AddScoped<IAssessmentAiService, AssessmentAiService>();
builder.Services.AddScoped<IAssessmentPdfImportService, AssessmentPdfImportService>();


builder.Services.AddScoped<IAttendanceService, AttendanceService>();
builder.Services.AddScoped<IEmployeeAttendanceService, EmployeeAttendanceService>();
builder.Services.AddScoped<IHrAttendanceService, HrAttendanceService>();
builder.Services.AddScoped<IHrLeaveService, HrLeaveService>();
builder.Services.AddScoped<IHrStudentService, HrStudentService>();
builder.Services.AddScoped<IHrCalendarService, HrCalendarService>();
builder.Services.AddSingleton<DateTimeService>();
builder.Services.AddSingleton<IDateTimeService>(sp => sp.GetRequiredService<DateTimeService>());
builder.Services.AddScoped<IStudentCourseService, StudentCourseService>();
builder.Services.AddScoped<IStudentSyllabusService,StudentSyllabusService>();
builder.Services.AddScoped<ICourseSyllabusService,CourseSyllabusService>();
builder.Services.AddScoped<ISyllabusPdfParserService, SyllabusPdfParserService>();


builder.Services.AddScoped<EmployeeIdentityService>();
builder.Services.AddScoped<IHrPerformanceService, HrPerformanceService>();
builder.Services.AddScoped<IHrResourceService, HrResourceService>();
builder.Services.AddScoped<IDashboardService, DashboardService>();
builder.Services.AddScoped<ISuperAdminDashboardService,SuperAdminDashboardService>();
builder.Services.AddScoped<ISkillService, SkillService>();
builder.Services.AddScoped<IHrAnnouncementService, HrAnnouncementService>();
builder.Services.AddScoped<IOrganizationService, OrganizationService>();
builder.Services.AddScoped<IStudentBatchService, StudentBatchService>();
builder.Services.AddScoped<IHrSettingsService, HrSettingsService>();
builder.Services.AddScoped<IBranchService, BranchService>();
builder.Services.AddScoped<IRecycleBinService, RecycleBinService>();

builder.Services.AddScoped<IDepartmentService, DepartmentService>();
builder.Services.AddScoped<ILeaveRequestService, LeaveRequestService>();

builder.Services.AddScoped<ITeamService, TeamService>();
builder.Services.AddScoped<IMentorService, MentorService>();

builder.Services.AddScoped<IPaymentService, PaymentService>();

// Public enrollment + UPI payment workflow
builder.Services.Configure<PublicEnrollmentOptions>(
    builder.Configuration.GetSection(PublicEnrollmentOptions.SectionName));
builder.Services.AddSingleton<IPrivateFileStorage, PrivateFileStorage>();
builder.Services.AddScoped<IPublicEnrollmentService, PublicEnrollmentService>();

// YOUPI PG (self-hosted UPI gateway): hosted checkout + signed webhooks.
// Off unless Youpi:ApiUrl, MerchantId, MerchantKey and WebhookSecret are all set.
builder.Services.Configure<YoupiOptions>(builder.Configuration.GetSection(YoupiOptions.SectionName));
// The institute whose public site is served at "/" (its catalogue lists only its own courses).
builder.Services.Configure<PublicSiteOptions>(builder.Configuration.GetSection(PublicSiteOptions.SectionName));
// Phase 6A.2: demo and contact leads for Kini EduHub (/platform), in the existing get_in_touches table.
builder.Services.AddScoped<PlatformLeadService>();
// Phase 6B: institute website templates (which plan may use which comes from PlanFeatures).
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.WebsiteTemplateService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.InstituteSiteService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.OrganizationWebsiteService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.WebsiteThemeService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.WebsitePeopleService>();
builder.Services.AddHttpClient<IYoupiGatewayClient, YoupiGatewayClient>(client => client.Timeout = TimeSpan.FromSeconds(15));
builder.Services.AddScoped<IYoupiWebhookService, YoupiWebhookService>();
// Stage 4: each institute's own YOUPI merchant for student course fees (linked by Super Admin).
builder.Services.AddScoped<OrganizationYoupiMerchantService>();
builder.Services.AddScoped<IOrganizationYoupiMerchantResolver>(sp => sp.GetRequiredService<OrganizationYoupiMerchantService>());
// Application Owner merchant (Youpi:Platform:*): subscription fees, its own webhook route and secret.
builder.Services.AddScoped<IYoupiPlatformWebhookService, YoupiPlatformWebhookService>();
builder.Services.AddScoped<IOrganizationActorResolver, OrganizationActorResolver>();
// HRMS Phase 1: work calendar (shift, holidays, weekly offs per day) and the attendance setup screens.
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IWorkCalendarService, TalentSphereAPI.Services.StaffAttendance.WorkCalendarService>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IAttendanceSetupService, TalentSphereAPI.Services.StaffAttendance.AttendanceSetupService>();
builder.Services.AddScoped<IOrganizationEnrollmentService, OrganizationEnrollmentService>();
builder.Services.AddScoped<IPasswordSetupService, PasswordSetupService>();
builder.Services.AddScoped<IPasswordResetTokenService, PasswordResetTokenService>();
builder.Services.AddScoped<ILeaveAttachmentService, LeaveAttachmentService>();
builder.Services.AddScoped<ICoursePosterService, CoursePosterService>();
builder.Services.AddScoped<IOrganizationLogoService, OrganizationLogoService>();
builder.Services.AddScoped<OrganizationBrandingService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Career.ICareerProfileService, TalentSphereAPI.Services.Career.CareerProfileService>();
// AI Interview Coach (Phase 2: foundation)
builder.Services.AddScoped<TalentSphereAPI.Services.Interview.IInterviewAccessGuard, TalentSphereAPI.Services.Interview.InterviewAccessGuard>();
builder.Services.AddSingleton<TalentSphereAPI.Services.Interview.IInterviewScoringService, TalentSphereAPI.Services.Interview.InterviewScoringService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Interview.IInterviewSessionService, TalentSphereAPI.Services.Interview.InterviewSessionService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Interview.IInterviewMentorService, TalentSphereAPI.Services.Interview.InterviewMentorService>();
// AI Interview Coach (Phase 5: hybrid evaluation). Off unless InterviewCoach:Ai:Enabled and a model + key are configured.
builder.Services.Configure<TalentSphereAPI.Services.Interview.Ai.InterviewAiOptions>(builder.Configuration.GetSection(TalentSphereAPI.Services.Interview.Ai.InterviewAiOptions.Section));
builder.Services.AddHttpClient<TalentSphereAPI.Services.Interview.Ai.IAiChatProvider, TalentSphereAPI.Services.Interview.Ai.OpenRouterChatProvider>(client => client.Timeout = TimeSpan.FromMinutes(2));
builder.Services.AddScoped<TalentSphereAPI.Services.Interview.Ai.IAIInterviewService, TalentSphereAPI.Services.Interview.Ai.AIInterviewService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Interview.IInterviewFollowUpService, TalentSphereAPI.Services.Interview.InterviewFollowUpService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Interview.IInterviewEvaluationService, TalentSphereAPI.Services.Interview.InterviewEvaluationService>();
builder.Services.AddScoped<IOrganizationSignatoryService, OrganizationSignatoryService>();
builder.Services.AddScoped<IFinanceOverviewService, FinanceOverviewService>();
builder.Services.AddScoped<IStudentEnrollmentQueryService, StudentEnrollmentQueryService>();
builder.Services.AddPublicEnrollmentRateLimits();
// AI Interview Coach: per-user limits (answers can call the paid AI provider).
TalentSphereAPI.Services.Interview.InterviewRateLimits.AddInterviewRateLimits(builder.Services);
// Kini AI Copilot (students, mentors, organization admins): reuses the Interview Coach OpenRouter provider.
TalentSphereAPI.Services.Assistant.AssistantRegistration.AddKiniAssistant(builder.Services, builder.Configuration);
TalentSphereAPI.Controllers.AssistantRateLimits.AddAssistantRateLimits(builder.Services);
builder.Services.AddHostedService<TalentSphereAPI.Services.Assistant.AssistantRetentionService>();
// Institute public AI admission assistant (guests on an institute's public pages): one engine for every institute,
// grounded in that institute's published data. Reuses the OpenRouter provider and the website services above.
builder.Services.Configure<TalentSphereAPI.Services.PublicAssistant.PublicAssistantOptions>(
    builder.Configuration.GetSection(TalentSphereAPI.Services.PublicAssistant.PublicAssistantOptions.Section));
builder.Services.AddSingleton<TalentSphereAPI.Services.PublicAssistant.PublicAssistantThrottle>();
builder.Services.AddScoped<TalentSphereAPI.Services.PublicAssistant.IPublicAssistantService, TalentSphereAPI.Services.PublicAssistant.PublicAssistantService>();
builder.Services.AddScoped<TalentSphereAPI.Services.PublicAssistant.PublicAssistantAdminService>();

builder.Services.AddScoped<IEmployeeService, EmployeeService>();
builder.Services.AddScoped<IHrEmployeeService, HrEmployeeService>();

builder.Services.AddScoped<ISuperAdminEmployeeService, SuperAdminEmployeeService>();
builder.Services.AddScoped<IEmployeeProfileService, EmployeeProfileService>();
builder.Services.AddScoped<EmployeeProfileIdentityService>();

builder.Services.AddScoped<ICourseService, CourseService>();

builder.Services.AddScoped<IAssessmentService, AssessmentService>();   
builder.Services.AddScoped<IAssessmentQuestionService, AssessmentQuestionService>();
builder.Services.AddScoped<IStudentAssessmentService, StudentAssessmentService>();
// Phase 7J: protected exam attempts (server clock, autosave, one active attempt, activity for review).
builder.Services.Configure<TalentSphereAPI.Services.Assessments.ExamSecurityOptions>(builder.Configuration.GetSection("ExamSecurity"));
builder.Services.AddScoped<TalentSphereAPI.Services.Assessments.IExamAttemptService, TalentSphereAPI.Services.Assessments.ExamAttemptService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Assessments.ExamMonitorService>();
builder.Services.AddHostedService<TalentSphereAPI.Services.Assessments.ExamAutoSubmitBackgroundService>();

builder.Services.AddScoped<IGoalService, GoalService>();

builder.Services.AddScoped<IStudentService, StudentService>();
// Phase 7D: website enquiry assignment, follow-ups and history.
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.WebsiteEnquiryWorkService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Websites.EnquiryActorFactory>();
builder.Services.AddHostedService<TalentSphereAPI.Services.Websites.EnquiryConversionBackgroundService>();
// Phase 7I: one active session (one device) per student account.
builder.Services.Configure<TalentSphereAPI.Services.Security.StudentSessionOptions>(builder.Configuration.GetSection("StudentSessions"));
builder.Services.AddScoped<TalentSphereAPI.Services.Security.IStudentSessionService, TalentSphereAPI.Services.Security.StudentSessionService>();
// HRMS Phase 1 (D8): staff sessions, approved devices and the check-in network list.
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IStaffSecuritySettingsProvider, TalentSphereAPI.Services.StaffAttendance.StaffSecuritySettingsProvider>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IStaffSessionService, TalentSphereAPI.Services.StaffAttendance.StaffSessionService>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IStaffPunchGuard, TalentSphereAPI.Services.StaffAttendance.StaffPunchGuard>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IStaffTodayService, TalentSphereAPI.Services.StaffAttendance.StaffTodayService>();
// HRMS Phase 1, Step 5: daily attendance processing (off per institute until a start date is set).
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IAttendanceSummaryService, TalentSphereAPI.Services.StaffAttendance.AttendanceSummaryService>();
// HRMS Phase 1, Step 6: monthly statements and month locking (same service as Step 5 daily processing) and the month gate.
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IMonthlyAttendanceService>(sp =>
    (TalentSphereAPI.Services.StaffAttendance.AttendanceSummaryService)sp.GetRequiredService<TalentSphereAPI.Services.StaffAttendance.IAttendanceSummaryService>());
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IAttendanceMonthGate, TalentSphereAPI.Services.StaffAttendance.AttendanceMonthGate>();
// HRMS Phase 2: attendance correction requests (endpoints come in step 2).
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IAttendanceCorrectionService, TalentSphereAPI.Services.StaffAttendance.AttendanceCorrectionService>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IAttendanceChangeRecorder, TalentSphereAPI.Services.StaffAttendance.AttendanceChangeRecorder>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IStaffAttendanceAccess>(sp => new TalentSphereAPI.Services.StaffAttendance.StaffAttendanceAccess(
    sp.GetRequiredService<TalentSphereAPI.Data.ApplicationDbContext>(), sp.GetRequiredService<TalentSphereAPI.Services.IOrganizationActorResolver>()));
builder.Services.AddHostedService<TalentSphereAPI.Services.StaffAttendance.DailyAttendanceFinalizer>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.IStaffDeviceAdminService, TalentSphereAPI.Services.StaffAttendance.StaffDeviceAdminService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Security.StudentSecurityAdminService>();

builder.Services.AddScoped<IReportsService, ReportsService>();

builder.Services.AddScoped<ISubscriptionService, SubscriptionService>();

builder.Services.AddScoped<IRoleService, RoleService>();
builder.Services.AddScoped<IRoleCompetencyService, RoleCompetencyService>();
builder.Services.AddScoped<ICompetencyService, CompetencyService>();
builder.Services.AddScoped<IBatchService, BatchService>();
builder.Services.AddScoped<ISuperAdminAuthService, SuperAdminAuthService>();
// Super Admin Phase 1: authenticator secrets (encrypted) + platform audit log.
builder.Services.AddSingleton<IMfaSecretProtector, MfaSecretProtector>();
builder.Services.AddScoped<IPlatformAuditLogger, PlatformAuditLogger>();
builder.Services.AddScoped<ISuperAdminAccountService, SuperAdminAccountService>();
builder.Services.AddScoped<ISuperAdminPlatformService, SuperAdminPlatformService>();
// Super Admin Phase 2: organization lifecycle (register, approve, suspend, activate).
builder.Services.AddScoped<IOrganizationLifecycleService, OrganizationLifecycleService>();

// Super Admin Phase 4: Kini EduHub subscription billing (separate from student course fees)
builder.Services.Configure<TalentSphereAPI.Services.Billing.SubscriptionBillingOptions>(builder.Configuration.GetSection("SubscriptionBilling"));
builder.Services.AddSingleton<TalentSphereAPI.Services.Billing.IPlatformSecretProtector, TalentSphereAPI.Services.Billing.PlatformSecretProtector>();
builder.Services.AddSingleton<TalentSphereAPI.Services.Billing.ISubscriptionInvoicePdf, TalentSphereAPI.Services.Billing.SubscriptionInvoicePdf>();
builder.Services.AddSingleton<TalentSphereAPI.Services.Billing.ISubscriptionAccessCache, TalentSphereAPI.Services.Billing.SubscriptionAccessCache>();
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.ISubscriptionPlanService, TalentSphereAPI.Services.Billing.SubscriptionPlanService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.IPlatformPaymentSettingsService, TalentSphereAPI.Services.Billing.PlatformPaymentSettingsService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.SubscriptionBillingService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.ISubscriptionBillingService>(sp => sp.GetRequiredService<TalentSphereAPI.Services.Billing.SubscriptionBillingService>());
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.IOrganizationApprovalHook>(sp => sp.GetRequiredService<TalentSphereAPI.Services.Billing.SubscriptionBillingService>());
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.IPlatformRevenueService, TalentSphereAPI.Services.Billing.PlatformRevenueService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Billing.ISubscriptionExpiryProcessor, TalentSphereAPI.Services.Billing.SubscriptionExpiryProcessor>();
builder.Services.AddHostedService<TalentSphereAPI.Services.Billing.SubscriptionExpiryBackgroundService>();

// Super Admin Phase 6: support tickets, announcements, notifications, reports, platform settings
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.PlatformSettingsService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.IPlatformNotifier, TalentSphereAPI.Services.Operations.PlatformNotifier>();
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.SupportTicketService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.AnnouncementService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.PlatformReportsService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.EmailOutboxProcessor>();
builder.Services.AddScoped<TalentSphereAPI.Services.Operations.SupportSlaMonitor>();
builder.Services.AddSingleton<TalentSphereAPI.Services.Operations.IPlatformEventPublisher, TalentSphereAPI.Services.Operations.PlatformEventPublisher>();
builder.Services.AddHostedService<TalentSphereAPI.Services.Operations.PlatformOperationsBackgroundService>();

// Super Admin Phase 5: features, usage limits, platform roles and permissions
builder.Services.AddSingleton<TalentSphereAPI.Services.Access.IEntitlementService, TalentSphereAPI.Services.Access.EntitlementService>();
builder.Services.AddSingleton<TalentSphereAPI.Services.Access.IPlatformPermissionService, TalentSphereAPI.Services.Access.PlatformPermissionService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Access.FeatureManagementService>();
builder.Services.AddScoped<TalentSphereAPI.Services.Access.PlatformRoleService>();
builder.Services.AddScoped<ILiveClassRecordingService, LiveClassRecordingService>();
builder.Services.AddScoped<ILiveClassDashboardService, LiveClassDashboardService>();
builder.Services.AddScoped<ILiveClassDropdownService, LiveClassDropdownService>();
builder.Services.AddScoped<ILiveClassService, LiveClassService>();
// Module-based course progress (syllabus versions, class reports, progress calculations).
builder.Services.AddScoped<TalentSphereAPI.Services.ModuleProgress.IProgressActorResolver, TalentSphereAPI.Services.ModuleProgress.ProgressActorResolver>();
builder.Services.AddScoped<TalentSphereAPI.Services.ModuleProgress.IModuleProgressService, TalentSphereAPI.Services.ModuleProgress.ModuleProgressService>();
builder.Services.AddScoped<TalentSphereAPI.Services.ModuleProgress.ISyllabusVersionService, TalentSphereAPI.Services.ModuleProgress.SyllabusVersionService>();
builder.Services.AddScoped<TalentSphereAPI.Services.CoursePlanning.ICoursePlanningService, TalentSphereAPI.Services.CoursePlanning.CoursePlanningService>();
builder.Services.AddScoped<TalentSphereAPI.Services.CoursePlanning.IClassSchedulingService, TalentSphereAPI.Services.CoursePlanning.ClassSchedulingService>();
builder.Services.AddScoped<TalentSphereAPI.Services.CoursePlanning.IClassSessionService, TalentSphereAPI.Services.CoursePlanning.ClassSessionService>();
builder.Services.AddScoped<TalentSphereAPI.Services.CoursePlanning.ITeachingReviewService, TalentSphereAPI.Services.CoursePlanning.TeachingReviewService>();
builder.Services.AddScoped<TalentSphereAPI.Services.StaffAttendance.ITeachingReviewSubjects, TalentSphereAPI.Services.StaffAttendance.TeachingReviewSubjects>();
builder.Services.AddScoped<IMentorDashboardService, MentorDashboardService>();

builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<
    TalentSphereAPI.Services.Tenancy.ITenantContext,
    TalentSphereAPI.Services.Tenancy.TenantContext>();

builder.Services.AddScoped<ILiveClassPdfService, LiveClassPdfService>();

builder.Services.AddScoped<INotificationService, NotificationService>();

builder.Services.AddScoped<IInvoiceService, InvoiceService>();

builder.Services.AddScoped<IInvoicePdfService, InvoicePdfService>();

builder.Services.AddSignalR();

builder.Services.AddScoped<ISignalRService, SignalRService>();

builder.Services.AddHostedService<ClassReminderBackgroundService>();
builder.Services.AddHostedService<EmployeeAttendanceBackgroundService>();

builder.Services.AddScoped<IAttendancePdfService, AttendancePdfService>();

builder.Services.AddScoped<IExcelExportService, ExcelExportService>();

builder.Services.AddHttpClient();

builder.Services.AddHttpClient<IOpenRouterService, OpenRouterService>(client =>
{
    client.Timeout = TimeSpan.FromMinutes(2);
});





builder.Services.Configure<MSG91Settings>(
    builder.Configuration.GetSection("MSG91"));

builder.Services.AddHttpClient<ISmsService, Msg91SmsService>();
builder.Services.AddScoped<ICalendarService, CalendarService>();


#endregion

builder.Services.AddScoped<IAttendanceProcessor, AttendanceProcessor>();

builder.Services.AddScoped<ZoomAttendanceProvider>();
builder.Services.AddScoped<GoogleMeetAttendanceProvider>();
builder.Services.AddScoped<JitsiAttendanceProvider>();
//builder.Services.AddScoped<TeamsAttendanceProvider>();
builder.Services.AddScoped<IMeetingAttendanceProvider, ZoomAttendanceProvider>();
builder.Services.AddScoped<IMeetingAttendanceProvider, GoogleMeetAttendanceProvider>();
//builder.Services.AddScoped<IMeetingAttendanceProvider, TeamsAttendanceProvider>();
builder.Services.AddScoped<IChatService, ChatService>();
builder.Services.AddScoped<IMeetingAttendanceProvider, JitsiAttendanceProvider>();

builder.Services.AddScoped<IMeetingProviderFactory, MeetingProviderFactory>();

builder.Services.AddScoped<IProfilePhotoService, ProfilePhotoService>();



#region JWT Authentication

var key = Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!);

builder.Services.AddAuthentication(options =>

{

    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;

    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;

})

.AddJwtBearer(options =>

{

    options.RequireHttpsMetadata = false;

    options.SaveToken = true;

    options.TokenValidationParameters = new TokenValidationParameters

    {

        ValidateIssuerSigningKey = true,

        IssuerSigningKey = new SymmetricSecurityKey(key),

        ValidateIssuer = true,

        ValidIssuer = builder.Configuration["Jwt:Issuer"],

        ValidateAudience = true,

        ValidAudience = builder.Configuration["Jwt:Audience"],

        ValidateLifetime = true,

        ClockSkew = TimeSpan.Zero

    };

    // A Super Admin who has only passed the password step (MFA challenge) or
    // still has to set up an authenticator (scope mfa_setup) may call the
    // two-step endpoints and nothing else, anywhere in the API.
    options.Events = new JwtBearerEvents
    {
        OnTokenValidated = async ctx =>
        {
            var principal = ctx.Principal;
            if (principal == null) return;

            var limited = principal.IsInRole(SuperAdminPolicies.MfaChallengeRole)
                || (principal.IsInRole(JwtService.SuperAdminRole)
                    && principal.FindFirst(SuperAdminPolicies.ScopeClaim)?.Value != SuperAdminPolicies.ScopeFull);

            var twoStepEndpoint =
                ctx.Request.Path.StartsWithSegments("/api/v1/SuperAdmin/login/mfa", StringComparison.OrdinalIgnoreCase) ||
                ctx.Request.Path.StartsWithSegments("/api/v1/SuperAdmin/mfa", StringComparison.OrdinalIgnoreCase);

            if (limited && !twoStepEndpoint)
            {
                ctx.Fail("Two-step verification is required.");
                return;
            }

            // Everyone in a pending, suspended or rejected organization loses
            // access at once (status cached briefly; changes invalidate it).
            if (!principal.IsInRole(JwtService.SuperAdminRole) &&
                int.TryParse(principal.FindFirst("OrganizationId")?.Value, out var organizationId) && organizationId > 0)
            {
                var guard = ctx.HttpContext.RequestServices.GetRequiredService<IOrganizationAccessGuard>();
                var status = await guard.GetStatusAsync(organizationId, ctx.HttpContext.RequestAborted);
                if (status is { } s && s != OrganizationStatus.Active)
                {
                    ctx.HttpContext.Response.Headers["X-Organization-Status"] = s.ToString();
                    ctx.Fail(OrganizationAccessGuard.MessageFor(s));
                    return;
                }
            }

            // HRMS Phase 0: a resigned or deactivated HR/Mentor employee loses access on the next request,
            // even with a token issued before the change (status changes invalidate the cached answer).
            var tokenRole = principal.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value;
            if (TalentSphereAPI.Services.Staff.StaffAccessGuard.IsEmployeeRole(tokenRole) &&
                int.TryParse(principal.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value, out var staffUserId))
            {
                var staffGuard = ctx.HttpContext.RequestServices.GetRequiredService<TalentSphereAPI.Services.Staff.IStaffAccessGuard>();
                if (await staffGuard.IsBlockedAsync(staffUserId, ctx.HttpContext.RequestAborted))
                {
                    ctx.HttpContext.Response.Headers["X-Staff-Status"] = "Inactive";
                    ctx.Fail(TalentSphereAPI.Services.Staff.StaffStatus.BlockedMessage);
                    return;
                }

                // HRMS Phase 1 (D8): with the institute's single-session switch on, only the staff member's newest
                // sign-in works; an older one is refused on its next request (X-Session-Status, like students).
                var staffSessions = ctx.HttpContext.RequestServices.GetRequiredService<TalentSphereAPI.Services.StaffAttendance.IStaffSessionService>();
                var staffProblem = await staffSessions.CheckAsync(staffUserId, principal.FindFirst(JwtService.SessionClaim)?.Value, ctx.HttpContext.RequestAborted);
                if (staffProblem != null)
                {
                    ctx.HttpContext.Response.Headers["X-Session-Status"] = staffProblem;
                    ctx.Fail("This sign-in is no longer active.");
                    return;
                }
            }

            // Phase 7I: a student token works only for the student's ONE active session (one device).
            // A newer sign-in elsewhere, sign-out, the institute's force logout, a password change, account
            // deletion or going idle ends it; the reason goes back in X-Session-Status.
            if (principal.IsInRole("Student") &&
                int.TryParse(principal.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value, out var studentUserId))
            {
                var sessions = ctx.HttpContext.RequestServices.GetRequiredService<TalentSphereAPI.Services.Security.IStudentSessionService>();
                var problem = await sessions.CheckAsync(studentUserId, principal.FindFirst(JwtService.SessionClaim)?.Value, ctx.HttpContext.RequestAborted);
                if (problem != null)
                {
                    ctx.HttpContext.Response.Headers["X-Session-Status"] = problem;
                    ctx.Fail("This sign-in is no longer active.");
                    return;
                }
            }
        }
    };

});

// Every endpoint requires a signed-in caller unless it is marked [AllowAnonymous]
// (sign-in, sign-up, public catalogue, enrollment, webhooks, contact forms).
builder.Services.AddAuthorization(options =>
{
    options.FallbackPolicy = new Microsoft.AspNetCore.Authorization.AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build();
});

builder.Services.AddMemoryCache();
builder.Services.AddSingleton<IOrganizationAccessGuard, OrganizationAccessGuard>();
builder.Services.AddSingleton<TalentSphereAPI.Services.Staff.IStaffAccessGuard, TalentSphereAPI.Services.Staff.StaffAccessGuard>();
// Phase 3: "does this record belong to the caller's organization?" for records scoped through a parent.
builder.Services.AddScoped<TalentSphereAPI.Authorization.ITenantGuard, TalentSphereAPI.Authorization.TenantGuard>();

#endregion
builder.Services.AddScoped<IValidator<CreateCourseDto>, CreateCourseDtoValidator>();
builder.Services.AddValidatorsFromAssemblyContaining<CreateLiveClassDtoValidator>();

builder.Services.AddScoped<IValidator<UpdateCourseDto>, UpdateCourseDtoValidator>();
builder.Services.AddApplicationInsightsTelemetry();
builder.Services.AddSingleton<
    IAuthorizationPolicyProvider,
    PermissionPolicyProvider>();

builder.Services.AddScoped<
    IAuthorizationHandler,
    PermissionAuthorizationHandler>();

// Opt-in: trust X-Forwarded-* only from configured proxies (nginx/ngrok).
var useForwardedHeaders = builder.Services.AddTrustedProxies(builder.Configuration);

var app = builder.Build();

// Database readiness, before the seeders and before any background job or endpoint starts (they start in app.Run).
// Migrations are never applied here: if the schema does not match this build, the process logs what is missing
// and exits instead of starting jobs that would fail against it.
if (!await TalentSphereAPI.Data.DatabaseSchemaGuard.IsReadyAsync(app.Services, app.Logger, app.Lifetime.ApplicationStopping))
{
    Environment.ExitCode = 1;
    return;
}

using (var scope = app.Services.CreateScope())
{
    var context = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();

    await DbSeeder.SeedSuperAdminAsync(context, app.Configuration,
        scope.ServiceProvider.GetRequiredService<ILoggerFactory>().CreateLogger("SuperAdminSeed"));

    // Interview Coach starter question bank: opt-in (InterviewCoach:SeedQuestionBank=true), insert-only, idempotent.
    if (TalentSphereAPI.Data.Seed.InterviewQuestionBankSeeder.IsEnabled(app.Configuration))
    {
        var added = await TalentSphereAPI.Data.Seed.InterviewQuestionBankSeeder.SeedAsync(context, DateTime.UtcNow);
        app.Logger.LogInformation("Interview question bank seed: {Added} new platform questions added.", added);
    }
}

{
    // Which YOUPI merchants are configured (yes/no only; never the values).
    var youpi = app.Services.GetRequiredService<Microsoft.Extensions.Options.IOptions<YoupiOptions>>().Value;
    app.Logger.LogInformation("YOUPI student merchant configured: {Student}; Application Owner merchant configured: {Platform}",
        youpi.IsConfigured, youpi.IsPlatformConfigured);
}

#region Middleware Pipeline

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// app.UseHttpsRedirection();

// IMPORTANT:
// CORS must run BEFORE StaticFiles so that
// /coursepdfs/*.pdf responses receive
// Access-Control-Allow-Origin.

if (useForwardedHeaders)
{
    // Must run first so rate limiting sees the real client IP.
    app.UseForwardedHeaders();
}

app.UseCors("AllowReactApp");

app.UseStaticFiles();

app.UseCustomExceptionMiddleware();

app.UseAuthentication();

// Endpoint-level rate limits ([EnableRateLimiting]). After authentication so per-user policies (Interview Coach)
// can see who is calling; the per-IP public policies behave the same here.
app.UseRateLimiter();

app.UseAuthorization();

// Phase 4 (decision D3): staff of an organization whose subscription isn't active are read-only.
app.UseMiddleware<TalentSphereAPI.Services.Billing.SubscriptionAccessMiddleware>();

app.MapControllers();

#endregion
app.MapHub<AttendanceHub>("/attendanceHub");

app.MapHub<NotificationHub>("/notificationHub");

app.MapHub<ChatHub>("/chatHub");

app.Run();


namespace TalentSphereAPI.Data
{
    /// <summary>
    /// Startup check that the database matches this backend build: every EF migration applied and every table and
    /// column of the model present (exact letter case where the server is case-sensitive, as on Linux).
    /// Retries a few times with a growing delay while MySQL is unreachable; reports problems and returns false
    /// otherwise. Never changes the database.
    /// </summary>
    internal static class DatabaseSchemaGuard
    {
        private const int MaxAttempts = 6;          // waits 2, 4, 8, 16, 32 s between attempts (about 1 minute)
        private const int MaxListed = 400;    // a startup failure lists everything the operator must fix

        public static async Task<bool> IsReadyAsync(IServiceProvider services, ILogger logger, CancellationToken ct)
        {
            for (var attempt = 1; ; attempt++)
            {
                try
                {
                    using var scope = services.CreateScope();
                    var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
                    var (problems, applied, tables, unknown) = await InspectAsync(db, ct);

                    foreach (var id in unknown)
                        logger.LogWarning("Database lists migration {MigrationId}, which this build does not contain (ignored).", id);

                    if (problems.Count == 0)
                    {
                        logger.LogInformation("Database schema check passed: {Applied} of this build's migrations applied, {Tables} tables verified.", applied, tables);
                        return true;
                    }

                    logger.LogCritical(
                        "Database schema does not match this backend build: {Count} problem(s) ({Pending} pending migrations). The API and background jobs were NOT started.{NewLine}{Problems}{NewLine}" +
                        "Apply the database update (database/KINI_Production_Database_Update.sql, see database/PRODUCTION_DEPLOYMENT.md), then start the backend again.",
                        problems.Count, problems.Count(p => p.StartsWith("Pending migration ", StringComparison.Ordinal)), Environment.NewLine,
                        string.Join(Environment.NewLine, problems.Take(MaxListed).Select(p => "  - " + p)) +
                            (problems.Count > MaxListed ? $"{Environment.NewLine}  ... and {problems.Count - MaxListed} more" : string.Empty),
                        Environment.NewLine);
                    return false;
                }
                catch (OperationCanceledException) when (ct.IsCancellationRequested)
                {
                    return false;
                }
                catch (Exception ex) when (TalentSphereAPI.Services.BackgroundJobErrors.IsTransient(ex) && attempt < MaxAttempts)
                {
                    var delay = TimeSpan.FromSeconds(Math.Pow(2, attempt));
                    logger.LogWarning("Database not reachable (attempt {Attempt} of {Max}): {DbError}. Retrying in {Delay} s.",
                        attempt, MaxAttempts, TalentSphereAPI.Services.BackgroundJobErrors.Describe(ex), delay.TotalSeconds);
                    if (!await TalentSphereAPI.Services.BackgroundJobErrors.DelayAsync(delay, ct)) return false;
                }
                catch (Exception ex)
                {
                    logger.LogCritical(ex, "Database check failed ({DbError}). The API and background jobs were NOT started. " +
                        "Check the connection settings (ConnectionStrings__DefaultConnection) and that MySQL is running.",
                        TalentSphereAPI.Services.BackgroundJobErrors.Describe(ex));
                    return false;
                }
            }
        }

        private static async Task<(List<string> Problems, int Applied, int Tables, List<string> Unknown)> InspectAsync(ApplicationDbContext db, CancellationToken ct)
        {
            var problems = new List<string>();
            var known = db.Database.GetMigrations().ToList();
            var applied = (await db.Database.GetAppliedMigrationsAsync(ct)).ToList();
            var appliedSet = applied.ToHashSet(StringComparer.Ordinal);
            // Pending migrations go last, so missing tables and columns (what queries actually fail on) are listed first.
            var pending = known.Where(m => !appliedSet.Contains(m)).Select(m => "Pending migration " + m).ToList();
            var unknown = applied.Where(m => !known.Contains(m, StringComparer.Ordinal)).ToList();

            // Current tables and columns of the connected database.
            var columns = new Dictionary<string, HashSet<string>>(StringComparer.Ordinal);
            var caseSensitive = true;
            var connection = db.Database.GetDbConnection();
            await db.Database.OpenConnectionAsync(ct);
            try
            {
                await using (var cmd = connection.CreateCommand())
                {
                    cmd.CommandText = "SELECT @@lower_case_table_names";
                    caseSensitive = Convert.ToInt32(await cmd.ExecuteScalarAsync(ct)) == 0;
                }
                await using (var cmd = connection.CreateCommand())
                {
                    cmd.CommandText = "SELECT TABLE_NAME, COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()";
                    await using var reader = await cmd.ExecuteReaderAsync(ct);
                    while (await reader.ReadAsync(ct))
                    {
                        var table = reader.GetString(0);
                        if (!caseSensitive) table = table.ToLowerInvariant();
                        if (!columns.TryGetValue(table, out var set))
                            columns[table] = set = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                        set.Add(reader.GetString(1));
                    }
                }
            }
            finally
            {
                await db.Database.CloseConnectionAsync();
            }

            var tables = 0;
            foreach (var table in db.Model.GetRelationalModel().Tables)
            {
                tables++;
                var key = caseSensitive ? table.Name : table.Name.ToLowerInvariant();
                if (!columns.TryGetValue(key, out var present))
                {
                    var other = caseSensitive ? columns.Keys.FirstOrDefault(k => string.Equals(k, table.Name, StringComparison.OrdinalIgnoreCase)) : null;
                    problems.Add(other != null
                        ? $"Missing table {table.Name} (a table named {other} exists: letter case differs)"
                        : $"Missing table {table.Name}");
                    continue;
                }
                problems.AddRange(table.Columns.Where(c => !present.Contains(c.Name)).Select(c => $"Missing column {table.Name}.{c.Name}"));
            }
            // Order: missing columns of existing tables, then missing tables, then pending migrations.
            problems = problems.OrderBy(p => p.StartsWith("Missing column ", StringComparison.Ordinal) ? 0 : 1).ToList();
            problems.AddRange(pending);
            return (problems, applied.Count - unknown.Count, tables, unknown);
        }
    }
}
