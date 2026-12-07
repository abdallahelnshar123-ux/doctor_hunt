enum WorkingDay {
  monday('Monday', DateTime.monday),
  tuesday('Tuesday', DateTime.tuesday),
  wednesday('Wednesday', DateTime.wednesday),
  thursday('Thursday', DateTime.thursday),
  friday('Friday', DateTime.friday),
  saturday('Saturday', DateTime.saturday),
  sunday('Sunday', DateTime.sunday);

  final String name;
  final int weekday;

  const WorkingDay(this.name, this.weekday);
}
