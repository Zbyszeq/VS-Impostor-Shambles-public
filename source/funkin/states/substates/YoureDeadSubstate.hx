package funkin.states.substates;

import funkin.backend.MusicBeatSubstate;
import funkin.states.PlayState;

import funkin.utils.CameraUtil;
import funkin.utils.MathUtil;

import funkin.objects.FunkinSprite;

import funkin.game.shaders.BloomShaderB;

import openfl.geom.Point;
import flixel.group.FlxGroup.FlxTypedGroup;

import haxe.Json;



typedef DeadBodyData = {
	@:optional var position:Array<Float>;
	@:optional var scale:Float;
	var animations:Array<DeadBodyAnimData>;
	var folder:String;
}

typedef DeadBodyAnimData = {
	var name:String;
	var prefix:String;
	var fps:Int;
	var offsets:Array<Float>;
	var loop:Bool;
}


class YoureDeadSubstate extends MusicBeatSubstate
{
	public static var instance:Null<YoureDeadSubstate> = null;

	var youdiedtext1:FlxText;
	var bloom:BloomShaderB;
	var optionGrp:FlxTypedGroup<FlxText> = new FlxTypedGroup<FlxText>();
	var deadSpr:FlxSprite = new FlxSprite();
	var continueText:FlxText;
	var quitText:FlxText;
	var arrowPointer:FlxSprite;

	var tape_1:FlxSprite;
	var tape_2:FlxSprite;
	var tape_3:FlxSprite;

	var deathStarted:Bool = false;

	var bodyName:String;

	var gameoverBody:FunkinSprite = new FunkinSprite();
	var bodyBeatAnims:Array<String> = [];

	var curSelected:Int = 0;

	final DEFAULT_BODY_NAME:String = "boyfriend";

	override function create()
	{
		instance = this;
		
		PlayState.instance?.scripts.set('inGameOver', true);
		
		Conductor.songPosition = 0;
		
		if (PlayState.instance?.scripts.call('onGameOverStart', []) != ScriptConstants.STOP_FUNC)
		{
			FlxG.sound.play(Paths.sound("gameOverStart"));
		}

		cameras = [CameraUtil.lastCamera];

		if(ClientPrefs.shaders && !ClientPrefs.lowQuality)
		{
			bloom = new BloomShaderB();
			bloom.Size.value = [64.0];
			bloom.Quality.value = [50.0];
			bloom.dim.value = [1.0];
			bloom.Directions.value = [64.0];
		}

		bodyName = (PlayState.instance?.gameoverBody != null) ? PlayState.instance.gameoverBody : DEFAULT_BODY_NAME;

		initComponents();

		startGameover();

		Conductor.bpmChangeMap.resize(0);
		Conductor.bpm = 122;
		
		super.create();
		
		PlayState.instance?.scripts.call('onGameOverPost', []);
	}

	function initComponents()
	{
		var behindTape:FlxSprite = new FlxSprite().loadGraphic(Paths.image("ui/death/police_tape"));
		behindTape.antialiasing = ClientPrefs.globalAntialiasing;
		behindTape.scale.set(0.8,0.8);
		behindTape.updateHitbox();
		behindTape.screenCenter();
		behindTape.y += 20;
		behindTape.angle = 150;
		behindTape.color = 0xFF333333;
		add(behindTape);

		initBody(bodyName);

		tape_1 = new FlxSprite().loadGraphic(Paths.image("ui/death/police_tape"));
		tape_1.antialiasing = ClientPrefs.globalAntialiasing;
		tape_1.scale.set(0.8,0.8);
		tape_1.updateHitbox();
		tape_1.setPosition(-550,-50);
		tape_1.angle = -10;
		add(tape_1);

		tape_2 = new FlxSprite().loadGraphic(Paths.image("ui/death/police_tape"));
		tape_2.antialiasing = ClientPrefs.globalAntialiasing;
		tape_2.scale.set(0.8,0.8);
		tape_2.updateHitbox();
		tape_2.setPosition(-600,500);
		tape_2.angle = -140;
		add(tape_2);

		tape_3 = new FlxSprite().loadGraphic(Paths.image("ui/death/police_tape"));
		tape_3.antialiasing = ClientPrefs.globalAntialiasing;
		tape_3.scale.set(0.8,0.8);
		tape_3.updateHitbox();
		tape_3.setPosition(150,500);
		tape_3.angle = -55;
		add(tape_3);

		youdiedtext1 = new FlxText(0, 40, 0, "YOU ARE");
		youdiedtext1.setFormat(Paths.font("vcr"), 35, FlxColor.WHITE, FlxTextAlign.CENTER);
		youdiedtext1.antialiasing = false;
		youdiedtext1.letterSpacing = 12;
		youdiedtext1.blend = ADD;
		youdiedtext1.screenCenter(X);
		youdiedtext1.alpha = 0.8;
		add(youdiedtext1);

		var youdiedtext2:FlxText = new FlxText(0, 80, 0, "[DEAD]");
		youdiedtext2.setFormat(Paths.font("vcr"), 120, FlxColor.RED, FlxTextAlign.CENTER);
		youdiedtext2.antialiasing = false;
		youdiedtext2.letterSpacing = 20;

		deadSpr = makePadded(youdiedtext2, 96);
		deadSpr.blend = ADD;
		deadSpr.alpha = 0.8;
		deadSpr.screenCenter(X);
		if(ClientPrefs.shaders) deadSpr.shader = bloom;
		add(deadSpr);

		continueText = new FlxText(0, FlxG.height - 100, 0, "CONTINUE");
		continueText.setFormat(Paths.font("vcr"), 35, FlxColor.WHITE, FlxTextAlign.CENTER);
		continueText.antialiasing = false;
		continueText.letterSpacing = 8;
		continueText.screenCenter(X);
		continueText.x -= 130;
		continueText.blend = ADD;
		continueText.alpha = 0.8;
		add(continueText);
		optionGrp.add(continueText);

		quitText = new FlxText(0, FlxG.height - 100, 0, "QUIT");
		quitText.setFormat(Paths.font("vcr"), 35, FlxColor.WHITE, FlxTextAlign.CENTER);
		quitText.antialiasing = false;
		quitText.letterSpacing = 8;
		quitText.screenCenter(X);
		quitText.x += 130;
		quitText.blend = ADD;
		quitText.alpha = 0.8;
		add(quitText);
		optionGrp.add(quitText);

		arrowPointer = new FlxSprite().loadGraphic(Paths.image("ui/death/arrow"));
		arrowPointer.antialiasing = ClientPrefs.globalAntialiasing;
		arrowPointer.setGraphicSize(-1, 35);
		arrowPointer.updateHitbox();
		arrowPointer.setPosition(continueText.x - arrowPointer.width - 5, continueText.y);
		arrowPointer.blend = ADD;
		arrowPointer.alpha = 0.8;
		add(arrowPointer);

		var shit_add:FlxSprite = new FlxSprite().loadGraphic(Paths.image("ui/death/shit_add"));
		shit_add.setGraphicSize(FlxG.width, FlxG.height);
		shit_add.updateHitbox();
		shit_add.screenCenter();
		shit_add.antialiasing = ClientPrefs.globalAntialiasing;
		shit_add.blend = ADD;
		add(shit_add);
	}

	function initBody(bodyName:String)
	{
		var bodyData:DeadBodyData = getDeadBodyData(bodyName);
		if (bodyData == null)
		{
			trace('Failed to load body data for "$bodyName". Using default body.');
			bodyData = getDeadBodyData(DEFAULT_BODY_NAME); //kinda dangerous if the default body is broken but idk
		}

		gameoverBody.loadAtlas('ui/death/bodies/${bodyData.folder}');

		for(anim in bodyData.animations)
		{
			gameoverBody.addAnimByPrefix(anim.name, anim.prefix, anim.fps, anim.loop);
			gameoverBody.addOffset(anim.name, anim.offsets[0], anim.offsets[1]);
			if(anim.name.startsWith("beatAnim"))
			{
				bodyBeatAnims.push(anim.name);
			}
		}
		if(gameoverBody.hasAnim("intro"))
			gameoverBody.playAnim("intro", true);
		else if(bodyBeatAnims.length > 0)
		{
			gameoverBody.playAnim(bodyBeatAnims[0], true);
			gameoverBody.finishAnim(); //just so it starts at the rest position
		}
		gameoverBody.scale.set(bodyData.scale,bodyData.scale);
		gameoverBody.updateHitbox();
		gameoverBody.screenCenter();
		gameoverBody.x += bodyData.position[0];
		gameoverBody.y += bodyData.position[1];
		gameoverBody.antialiasing = ClientPrefs.globalAntialiasing;
		add(gameoverBody);
	}

	function changeSelection(x:Int)
	{
		curSelected += x;
		if(curSelected < 0) curSelected = optionGrp.members.length - 1;
		if(curSelected > optionGrp.members.length - 1) curSelected = 0;
		FlxG.sound.play(Paths.sound("scrollMenu"), 0.6);

		optionGrp.forEach(function(option:FlxSprite){
			option.alpha = 0.25;
		});
		optionGrp.members[curSelected].alpha = 0.8;

		arrowPointer.x = optionGrp.members[curSelected].x - arrowPointer.width - 5;
	}
	
	override function update(elapsed:Float)
	{
		PlayState.instance?.scripts.call('onUpdate', [elapsed]);
		super.update(elapsed);

		var camZoomDif = CameraUtil.lastCamera.zoom - 1;

		var finalDif = 1 + camZoomDif * 2;

		tape_1.setPosition(-550 * finalDif,-50 * finalDif);
		tape_2.setPosition(-600 * finalDif,500 * finalDif);
		tape_3.setPosition(150 * finalDif,500 * finalDif);

		if (!isEnding) CameraUtil.lastCamera.zoom = MathUtil.decayLerp(CameraUtil.lastCamera.zoom, 1, 2.6, elapsed);

		if(deathStarted && !isEnding)
		{
			var mult = MathUtil.decayLerp(deadSpr.scale.x, 1, 9, elapsed);
			deadSpr.scale.set(mult, mult);

			if(bloom != null) bloom.Size.value = [MathUtil.decayLerp(bloom.Size.value[0], 64, 9, elapsed)];

			if(controls.UI_LEFT_P)
				changeSelection(-1);
			if(controls.UI_RIGHT_P)
				changeSelection(1);

			if (controls.ACCEPT)
			{
				switch(curSelected)
				{
					case 0:
						if (PlayState.instance?.scripts.call('onGameOverConfirm', []) != ScriptConstants.STOP_FUNC) endBullshit();
					case 1:
						if (PlayState.instance?.scripts.call('onGameOverCancel', []) != ScriptConstants.STOP_FUNC)
						{
							FlxG.sound.music.stop();
							PlayState.deathCounter = 0;
							PlayState.seenCutscene = false;
							
							MainMenuState.queuedSubstate = new ServersState(true);
							FlxG.switchState(() -> new MainMenuState());
							
							FunkinSound.playMusic(Paths.music('freakyMenu'));
						}
				}
				
			}
		}
		
		if (FlxG.sound.music.playing)
		{
			Conductor.songPosition = FlxG.sound.music.time;
		}
		
		PlayState.instance?.scripts.call('onUpdatePost', [elapsed]);
	}

	function startGameover()
	{
		var redflash:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.RED);
		redflash.cameras = [CameraUtil.lastCamera];
		redflash.blend = OVERLAY;
		add(redflash);

		FlxTween.tween(redflash, {alpha: 0}, 1, {ease: FlxEase.sineIn});
		CameraUtil.lastCamera.zoom = 5;
		deadSpr.scale.set(10,10);
    	deadSpr.alpha = 0;
		deadSpr.angle = -20;

		optionGrp.forEach(function(spr:FlxSprite) {
			spr.alpha = 0;
		});
		arrowPointer.alpha = 0;
		youdiedtext1.alpha = 0;

		new FlxTimer().start(2, function(tmr:FlxTimer) {
        	FlxTween.tween(youdiedtext1, {alpha: 0.8}, 0.5, {ease: FlxEase.expoIn});
		});
		new FlxTimer().start(2.5, function(tmr:FlxTimer) {
			FlxTween.tween(deadSpr, {alpha: 0.8, angle:5}, 0.5, {ease: FlxEase.expoIn, onComplete: function(twn:FlxTween){
				new FlxTimer().start(1/24, function(tmr:FlxTimer){
					deadSpr.angle = 0;
					deadSpr.scale.set(1,1);
				});
			}});
			FlxTween.tween(deadSpr.scale, {x: 0.9, y: 0.9}, 0.5, {ease: FlxEase.expoIn});
		});
		new FlxTimer().start(3, function(tmr:FlxTimer) {
			FlxG.sound.play(Paths.sound("youredead"));
		});

		new FlxTimer().start(4, function(tmr:FlxTimer) {
			for(num => member in optionGrp.members)
			{
				if(num != curSelected) FlxTween.tween(member, {alpha: 0.25}, 0.2, {ease: FlxEase.expoIn});
			}
			FlxTween.tween(optionGrp.members[curSelected], {alpha: 0.8}, 0.2, {ease: FlxEase.expoIn});
			FlxTween.tween(arrowPointer, {alpha: 0.8}, 0.2, {ease: FlxEase.expoIn});
			coolStartDeath();
		});
	}
	
	/**
	 *	Triggers the game over music after the intro.
	 * @param volume 
	 */
	function coolStartDeath(?volume:Float = 1):Void
	{
		FunkinSound.playMusic(Paths.music("gameOverLoop"), volume);
		
		PlayState.instance?.scripts.call('deathAnimStart', [volume]);

		//prioritize the beat anims cuz i think they're cooler
		if(bodyBeatAnims.length != 0)
			gameoverBody.playAnim(FlxG.random.getObject(bodyBeatAnims));
		else if(gameoverBody.hasAnim("loop") && bodyBeatAnims.length == 0)
			gameoverBody.playAnim("loop", true);

		deathStarted = true;
	}
	
	/**
	 * Flag to prevent spamming of `endBullshit`
	 */
	var isEnding:Bool = false;
	
	/**
	 *	Finishes the game over and restarts the game.
	 */
	function endBullshit():Void
	{
		if (!isEnding)
		{
			isEnding = true;
			FlxG.sound.music.stop();
			FlxG.sound.play(Paths.music("gameOverEnd"));

			if(gameoverBody.hasAnim("confirm")) gameoverBody.playAnim("confirm", true);

			CameraUtil.lastCamera.fade(FlxColor.BLACK, 1.5, false, function() {
				FlxG.resetState();
			});
			FlxTween.tween(CameraUtil.lastCamera, {zoom: 15}, 1.5, {ease: FlxEase.cubeIn});
			PlayState.instance?.scripts.call('onGameOverConfirm', [true]);
		}
	}
	
	override function beatHit()
	{
		PlayState.instance?.scripts.call('onBeatHit', []);

		if(deathStarted)
		{
			if(curBeat%2==0)
			{
				if(bodyBeatAnims.length != 0) gameoverBody.playAnim(FlxG.random.getObject(bodyBeatAnims));
			}
			if(curBeat%4==0)
			{
				CameraUtil.lastCamera.zoom = 1.005;
				if(bloom != null) bloom.Size.value = [96];
				deadSpr.scale.set(1.05,1.05);
			}
		}

		super.beatHit();
	}
	
	override function stepHit()
	{
		PlayState.instance?.scripts.call('onStepHit', []);
		super.stepHit();
	}
	
	override function destroy()
	{
		instance = null;
		super.destroy();
	}

	function makePadded(text:FlxText, pad:Int):FlxSprite
	{
		text.drawFrame(true); // make sure the text bitmap is up to date
		var src = text.pixels;

		var spr = new FlxSprite(text.x - pad, text.y - pad);
		spr.makeGraphic(src.width + pad * 2, src.height + pad * 2, 0x00000000, true);
		spr.pixels.copyPixels(src, src.rect, new Point(pad, pad));
		spr.dirty = true;
		return spr;
	}

	function getDeadBodyData(bodyName:String):DeadBodyData
	{
		final bodiesDir:String = '${Paths.UI_PREFIX}death/bodies';
		final jsonPath:String = 'images/$bodiesDir/$bodyName.json';

		if (!Paths.fileExists(jsonPath)) return null;

		var data:Null<DeadBodyData> = null;
		try
		{
			data = Json.parse(Paths.getTextFromFile(jsonPath));
		}
		catch (e)
		{
			trace('Failed to parse body JSON "$jsonPath": $e');
			return null;
		}
		
		if (data == null || data.animations == null || data.animations.length == 0)
		{
			trace('Body JSON "$jsonPath" has no frames');
			return null;
		}
		return data;
	}
}
