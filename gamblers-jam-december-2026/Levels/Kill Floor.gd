extends Area3D


func _on_body_entered(body):
	body._death()
	print("kill floor death")
