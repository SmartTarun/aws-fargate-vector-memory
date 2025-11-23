# =============================================================================
# STORAGE (EFS)
# =============================================================================

resource "aws_efs_file_system" "vector_store" {
  creation_token = "${var.project_name}-vector-store"
  encrypted      = true
  tags = {
    Name = "${var.project_name}-vectordb-storage"
  }
}

resource "aws_efs_mount_target" "mount" {
  count           = 2
  file_system_id  = aws_efs_file_system.vector_store.id
  subnet_id       = aws_subnet.private[count.index].id
  security_groups = [aws_security_group.efs_sg.id]
}
