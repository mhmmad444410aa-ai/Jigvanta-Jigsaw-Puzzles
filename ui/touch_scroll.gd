extends ScrollContainer
# Explicit touch ownership prevents photo buttons from stealing vertical swipes.
var pointer_id:int=-2
var first=Vector2.ZERO
var last=Vector2.ZERO
var moved=false
var tap_button:BaseButton
var fraction:float=0.0

func _ready():
	horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	scroll_deadzone=12

func local_point(p:Vector2)->Vector2:
	return get_global_transform_with_canvas().affine_inverse()*p

func contains(p:Vector2)->bool:
	return Rect2(Vector2.ZERO,size).has_point(local_point(p))

func button_at(node:Node,p:Vector2)->BaseButton:
	for i in range(node.get_child_count()-1,-1,-1):
		var child:Node=node.get_child(i)
		if child is CanvasItem and not child.is_visible_in_tree(): continue
		if child is Control and child.clip_contents and not Rect2(Vector2.ZERO,child.size).has_point(child.get_global_transform_with_canvas().affine_inverse()*p): continue
		var found:BaseButton=button_at(child,p)
		if found!=null: return found
	if node is BaseButton and not node.disabled and Rect2(Vector2.ZERO,node.size).has_point(node.get_global_transform_with_canvas().affine_inverse()*p):
		return node
	return null

func begin_pointer(id:int,p:Vector2):
	pointer_id=id
	first=local_point(p)
	last=first
	fraction=0.0
	moved=false
	tap_button=button_at(self,p)

func move_pointer(p:Vector2):
	var local:Vector2=local_point(p)
	if not moved and local.distance_to(first)>12.0:
		moved=true
		tap_button=null
		last=first
	if moved:
		fraction+=last.y-local.y
		var amount:int=int(fraction)
		fraction-=amount
		var bar:VScrollBar=get_v_scroll_bar()
		scroll_vertical=clampi(scroll_vertical+amount,0,maxi(0,int(bar.max_value-bar.page)))
		last=local

func finish_pointer(p:Vector2,cancelled:bool=false):
	var action:BaseButton=tap_button
	var activate:bool=not cancelled and not moved and is_instance_valid(action) and contains(p) and action==button_at(self,p)
	pointer_id=-2
	tap_button=null
	if activate: action.pressed.emit()

func _input(event:InputEvent):
	if not is_visible_in_tree(): return
	if event is InputEventScreenTouch:
		if event.pressed and pointer_id==-2 and contains(event.position):
			begin_pointer(event.index,event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and pointer_id==event.index:
			get_viewport().set_input_as_handled()
			finish_pointer(event.position,event.canceled)
	elif event is InputEventScreenDrag and event.index==pointer_id:
		move_pointer(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.device==InputEvent.DEVICE_ID_EMULATION:
			if contains(event.position) or pointer_id>=0: get_viewport().set_input_as_handled()
			return
		if event.pressed and pointer_id==-2 and contains(event.position):
			# Preserve native scrollbar dragging.
			var bar:VScrollBar=get_v_scroll_bar()
			if bar.get_global_rect().has_point(event.position): return
			begin_pointer(-1,event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and pointer_id==-1:
			get_viewport().set_input_as_handled()
			finish_pointer(event.position)
	elif event is InputEventMouseMotion:
		if pointer_id==-1:
			move_pointer(event.position)
			get_viewport().set_input_as_handled()
		elif event.device==InputEvent.DEVICE_ID_EMULATION and (pointer_id>=0 or contains(event.position)):
			get_viewport().set_input_as_handled()
