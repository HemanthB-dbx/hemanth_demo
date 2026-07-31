output "directory_paths" {
  value       = [for d in databricks_directory.this : d.path]
  description = "Paths of the directories created."
}
