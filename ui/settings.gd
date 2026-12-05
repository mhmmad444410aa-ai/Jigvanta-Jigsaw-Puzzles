extends Control
var app:Control
const INK=Color("243b35")
func configure(owner_app:Control):
	app=owner_app
	var bg=ColorRect.new()
	bg.color=Color("eee5d3")
	bg.size=Vector2(720,1280)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var header=ColorRect.new()
	header.color=INK
	header.size=Vector2(720,116)
	header.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(header)
	var back=app.place_button(self,app.phrase(["Back","رجوع","Voltar","Назад","Geri"]),Rect2(20,24,130,68),app.show_home,Color("24576d"))
	back.name="SettingsBack"
	var title=app.place_label(self,app.phrase(["Settings","الإعدادات","Configurações","Настройки","Ayarlar"]),Rect2(160,18,536,84),43,Color("fff5df"))
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	app.place_label(self,app.phrase(["Game preferences","تفضيلات اللعبة","Preferências","Настройки игры","Oyun tercihleri"]),Rect2(30,142,660,64),32,INK)
	var sound=app.place_button(self,app.phrase(["Sound effects","المؤثرات الصوتية","Efeitos sonoros","Звуковые эффекты","Ses efektleri"])+": "+("ON ✓" if app.sound_enabled else "OFF ×"),Rect2(26,214,668,90),func(): app.sound_enabled=not app.sound_enabled; app.persist_rewards(); app.show_languages(),Color("23864d") if app.sound_enabled else Color("24576d"))
	sound.name="SettingsSound"
	var guide=app.place_button(self,app.phrase(["Board guide","دليل اللوحة","Guia do tabuleiro","Подсказка на поле","Tahta kılavuzu"])+": "+("✓" if app.preferred_guide else "×"),Rect2(26,322,668,90),func(): app.preferred_guide=not app.preferred_guide; app.persist_rewards(); app.show_languages(),Color("23864d") if app.preferred_guide else Color("24576d"))
	guide.name="SettingsGuide"
	app.place_label(self,app.w(2),Rect2(30,446,660,62),34,INK)
	var names={"en":"English","ar":"العربية","pt":"Português (Brasil)","ru":"Русский","tr":"Türkçe"}
	for i in range(5):
		var code:String=["en","ar","pt","ru","tr"][i]
		var b=app.place_button(self,str(names[code])+("  ✓" if app.lang==code else ""),Rect2(26,518+i*108,668,88),func(): app.select_language(code),Color("23864d") if app.lang==code else Color("24576d"))
		b.name="Language_"+code
	var footer=app.place_button(self,app.w(5),Rect2(26,1090,668,100),app.show_home,Color("23864d"))
	footer.name="SettingsHome"
