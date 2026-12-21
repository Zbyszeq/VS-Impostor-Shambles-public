package funkin.states;

import funkin.backend.plugins.ModPlugin;
import funkin.states.extrastuff.BGStars;
import funkin.states.extrastuff.BGBeans;
import funkin.data.WeekData;

@:nullSafety
class TitleState extends MusicBeatState
{
	public static var initialized:Bool = false;
	public static var closedState:Bool = false;
	
	var skippedIntro:Bool = false;
	var transitioning:Bool = false;
	public static var titleEasterEgg:Bool = false;
	
	public static var logoscale:Float = -1;
	public static var logoPos:Array<Float> = [0, 0];
	public static var titleY:Float = 230;
	
	var logo:Null<FlxSprite>;
	var wackyText:Null<FlxText>;
	
	var pressenter:Null<FlxText>;
	var pressentertwn:Null<FlxTween>;
	
	public static function init():Void
	{
		DiscordClient.changeLargeImage('icon');
		FunkinAssets.cache.clearStoredMemory();
		FunkinAssets.cache.clearUnusedMemory();
		
		if (FlxG.save.data.flashing == null && !FlashingState.leftState)
		{
			CoolUtil.setTransSkip();
			FlxG.switchState(FlashingState.new);
		}
	}
	
	override public function create():Void
	{
		init();
		
		initStateScript();
		
		super.create();
		if(!initialized)
		{
			if (FlxG.random.int(1, 1000) == 1)
				titleEasterEgg = true;
		}
		Conductor.bpm = 45;
		if (!initialized && FlxG.sound.music == null) {
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
			FlxG.sound.music.fadeIn(4, 0, 0.7);
		}
		
		var purpleBG:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF0C0813);
		purpleBG.screenCenter();
		add(purpleBG);

		add(BGStars.get().dir(LEFT));
		BGBeans.readJSONBeans();

		add(BGBeans.get());

		var shit_glow:FlxSprite = new FlxSprite().loadGraphic(Paths.image("ui/menus/glow"));
		shit_glow.setGraphicSize(FlxG.width, FlxG.height);
		shit_glow.updateHitbox();
		shit_glow.screenCenter();
		shit_glow.antialiasing = ClientPrefs.globalAntialiasing;
		shit_glow.alpha = 1;
		shit_glow.blend = ADD;
		add(shit_glow);

		logo = new FlxSprite().loadGraphic(Paths.image("ui/logo"));
		// if (SussyMenu.logoscale != -1)
		// 	logo.scale.set(SussyTitle.logoscale, SussyTitle.logoscale);
		logo.scrollFactor.set();
		logo.scale.set(0.75, 0.75);
		logo.screenCenter();
		logo.antialiasing = ClientPrefs.globalAntialiasing;
		logoPos = [logo.x, logo.y];

		wackyText = new FlxText(0, titleY, 0, "FRIDAY NIGHT FUNKIN' - VS IMPOSTOR");
		wackyText.setFormat(Paths.font("codename.ttf"), 30, FlxColor.WHITE, LEFT);
		wackyText.x = logo.x + (logo.width - wackyText.width) / 2;
		wackyText.scale.set(1, 1);
		if (titleEasterEgg)
			wackyText.text = "FRIDAY NIGHT FUNKIN' - VS IMPTOTOR"; // get it? its funny because its misspelled

		add(wackyText);
		add(logo);

		pressenter = new FlxText(0, 0, 0, "PRESS ENTER TO PLAY");
		pressenter.setFormat(Paths.font("sus.ttf"), 60, FlxColor.WHITE, CENTER);
		pressenter.y = FlxG.height - pressenter.height - 50;
		pressenter.screenCenter(X);
		pressenter.alpha = 0;
		add(pressenter);

		new FlxTimer().start(initialized ? 0.5 : 3, function(tmr:FlxTimer) {
			if (!transitioning)
				pressentertwn = FlxTween.tween(pressenter, {alpha: 1}, 1, {ease: FlxEase.quadOut});
		}, 1);
		
		initialized = true;
		
		persistentUpdate = true;
		
		FlxG.mouse.visible = false;
	}

	private var stepSynced:Bool = false;
	
	override function update(elapsed:Float)
	{
		if (!stepSynced)
		{
			stepSynced = true;
			updateCurStep();
			updateBeat();
		}
		
		final oldStep:Int = curStep;
		if (FlxG.sound.music != null) Conductor.songPosition = FlxG.sound.music.time;

		logoscale = FlxMath.lerp(0.75, logo?.scale.x ?? 1, Math.exp(-elapsed * 5));
		logo?.scale.set(logoscale, logoscale);

		var mult = FlxMath.lerp(1, pressenter?.scale.x ?? 1, Math.exp(-elapsed * 9));
		pressenter?.scale.set(mult, mult);

		if (controls.ACCEPT && !transitioning) {
			transitioning = true;
			FlxG.sound.play(Paths.sound('confirmMenu'));
			MainMenuState.skipTransition = false;
			pressenter?.scale.set(0.6, 0.6);
			if (pressentertwn != null)
				pressentertwn.cancel();
			FlxTween.tween(pressenter, {alpha: 0}, 0.2, {ease: FlxEase.quadOut});
			new FlxTimer().start(0.6, function(tmr:FlxTimer) {
				CoolUtil.setTransSkip(true, true);
				CoolUtil.switchState(new funkin.states.MainMenuState());
			}, 1);
		}
		
		super.update(elapsed);
	}
	
	var sickBeats:Int = 0; // Basically curBeat but won't be skipped if you hold the tab or resize the screen
	
	override function beatHit()
	{
		super.beatHit();
		logo?.scale.set(0.765, 0.765);
	}
}
