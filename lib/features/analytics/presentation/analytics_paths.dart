/// Routes of the analytics screens (spec 085 contracts/ui-contract.md).
///
/// Kept apart from the router so any screen can link to them without
/// importing another screen.
const analyticsPath = '/analytics';

/// Reportes (spec 086), shell branch 47.
const analyticsReportsPath = '/analytics/reports';

/// Explorar (spec 086), shell branch 48.
const analyticsExplorePath = '/analytics/explore';

/// An alert's drill-down, a top-level route opened with `push`.
const analyticsDetailPath = '/analytics/detail';
