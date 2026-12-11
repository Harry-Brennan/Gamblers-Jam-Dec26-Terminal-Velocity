extends Node3D

func _ready():
	$MeshInstance3D.visible = false

func _on_checkpoint_area_body_shape_entered(body_rid, body, body_shape_index, local_shape_index):
	body._reached_checkpoint(self)
