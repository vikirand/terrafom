# cluster
resource "aws_ecs_cluster" "example-cluster" {
  name = "example-cluster"
}

resource "aws_launch_template" "ecs-example-launch-template" {
  name_prefix   = "ecs-launch-template"
  image_id      = var.ECS_AMIS[var.AWS_REGION]
  instance_type = var.ECS_INSTANCE_TYPE
  key_name      = aws_key_pair.mykeypair.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.ecs-ec2-role.name
  }

  vpc_security_group_ids = [aws_security_group.ecs-securitygroup.id]

  user_data = base64encode("#!/bin/bash\necho ECS_CLUSTER=${aws_ecs_cluster.example-cluster.name} >> /etc/ecs/ecs.config")

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "ecs-example-autoscaling" {
  name                = "ecs-example-autoscaling"
  vpc_zone_identifier = [aws_subnet.main-public-1.id, aws_subnet.main-public-3.id]
  min_size            = 1
  max_size            = 1

  launch_template {
    id      = aws_launch_template.ecs-example-launch-template.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "ecs-ec2-container"
    propagate_at_launch = true
  }
}

