enum UserPreference {
  defaultCampus(String),
  cafeteria(String),
  departure(int),
  studyRoom(int),
  cinema(int),
  homeWidgets(List<String>),
  theme(int),
  calendarColors(String),
  browser(bool),
  // Persisted under its name; kept from the StudentCard era so the
  // "show TUM Card picture" setting survives the rename.
  studentCardPicture(bool),
  failedGrades(bool),
  weekends(bool),
  hiddenCalendarEntries(bool),
  calendarSync(bool),
  calendarTab(int);

  final Type type;

  const UserPreference(this.type);
}
