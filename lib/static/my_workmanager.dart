enum MyWorkmanager {
  periodic("com.dicoding.restogoApp", "com.dicoding.restogoApp");

  final String uniqueName;
  final String taskName;

  const MyWorkmanager(this.uniqueName, this.taskName);
}
