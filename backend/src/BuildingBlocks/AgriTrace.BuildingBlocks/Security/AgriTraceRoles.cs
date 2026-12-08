namespace AgriTrace.BuildingBlocks.Security;

/// <summary>
/// 12 vai tro RBAC theo SRS Muc 2.1 - 2.2.
/// </summary>
public static class AgriTraceRoles
{
    public const string Farm = "FARM";
    public const string QualityAssurance = "QA";
    public const string Processing = "PROC";
    public const string Dispatcher = "DISP";
    public const string Driver = "DRV";
    public const string Retail = "RET";
    public const string RecallCommander = "RC";
    public const string Auditor = "AUD";
    public const string Admin = "ADM";
    public const string PlatformSre = "SRE";
    public const string Public = "PUB";
    public const string Device = "DEV";
}
