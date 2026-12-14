/// No browser history off the web: the caller pops in the app instead.
bool platformHistoryBack() => false;

/// No page to reload off the web: the caller offers Go to home only.
bool platformReload() => false;
