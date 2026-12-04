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
	progress.text="0 / "+str(app.cols*app.rows)+" "+app.w(7)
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
		var event: Signal=entry[2]
		b.pressed.connect(event.emit)
	for b in [$Footer/Previous,$Footer/Next]:
		app.style_button(b,Color("24576d"))
	$Footer/Previous.pressed.connect(func(): page_requested.emit(-1))
	$Footer/Next.pressed.connect(func(): page_requested.emit(1))
	var fill=StyleBoxFlat.new()
	fill.bg_color=Color("e7b758")
	fill.set_corner_radius_all(11)
	meter.add_theme_stylebox_override("fill",fill)
	var track=StyleBoxFlat.new()
	track.bg_color=Color("203c35")
	track.set_corner_radius_all(11)
	meter.add_theme_stylebox_override("background",track)
