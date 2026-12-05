extends Control
signal home_requested
signal hint_requested
signal page_requested(delta: int)
signal preview_requested
signal edges_requested
signal shuffle_requested
@onready var progress: Label = $Header/Progress
@onready var elapsed: Label = $Header/Elapsed
@onready var meter: ProgressBar = $Header/Meter
@onready var tray_label: Label = $TrayLabel
func configure(app: Control):
	progress.text=app.progress_text()
	progress.text_direction=Control.TEXT_DIRECTION_AUTO
	elapsed.text_direction=Control.TEXT_DIRECTION_LTR
	$Filters.position.y+=app.layout_extra*0.48
	$TrayLabel.position.y+=app.layout_extra*0.48
	$Footer.position.y+=app.layout_extra
	progress.add_theme_color_override("font_color",Color("fff5df"))
	elapsed.add_theme_color_override("font_color",Color("e8c795"))
	tray_label.add_theme_color_override("font_color",Color("243b35"))
	tray_label.add_theme_font_size_override("font_size",25)
	meter.max_value=app.cols*app.rows
	var actions = [
		[$Header/Home,app.w(5),home_requested,Color("24576d")],
		[$Header/Hint,app.w(4),hint_requested,Color("23864d")],
		[$Filters/Edges,app.phrase(["Edges","الحواف","Bordas","Края","Kenarlar"]),edges_requested,Color("24576d")],
		[$Filters/Shuffle,app.phrase(["Shuffle","خلط","Misturar","Перемешать","Karıştır"]),shuffle_requested,Color("24576d")],
		[$Footer/Preview,app.phrase(["Preview","معاينة","Prévia","Образец","Önizleme"]),preview_requested,Color("23864d")]
	]
	for entry in actions:
		var b: Button=entry[0]
		b.text=entry[1]
		app.style_button(b,entry[3])
		b.add_theme_font_size_override("font_size",30)
		var event: Signal=entry[2]
		b.pressed.connect(event.emit)
	for b in [$Footer/Previous,$Footer/Next]:
		app.style_button(b,Color("24576d"))
		b.add_theme_font_size_override("font_size",42)
	$Footer/Previous.pressed.connect(func(): page_requested.emit(-1))
	$Footer/Next.pressed.connect(func(): page_requested.emit(1))
	var fill=StyleBoxFlat.new()
	fill.bg_color=Color("edc16f")
	fill.set_border_width_all(1)
	fill.border_color=Color("f7d9a0")
	fill.set_corner_radius_all(11)
	meter.add_theme_stylebox_override("fill",fill)
	var track=StyleBoxFlat.new()
	track.bg_color=Color("102821")
	track.set_border_width_all(1)
	track.border_color=Color("668276")
	track.set_corner_radius_all(11)
	meter.add_theme_stylebox_override("background",track)

func update_state(app:Control,pages:int):
	$Footer/Previous.disabled=app.tray_page<=0
	$Footer/Next.disabled=app.tray_page>=pages-1
	$Filters/Edges.text=app.phrase(["Edges","الحواف","Bordas","Края","Kenarlar"])+(" ✓" if app.edge_only else "")
	app.style_button($Filters/Edges,Color("23864d") if app.edge_only else Color("24576d"))
	$Filters/Edges.add_theme_font_size_override("font_size",30)
