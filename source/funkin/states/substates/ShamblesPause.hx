package funkin.states.substates;

import funkin.states.*;
import funkin.objects.*;
import funkin.scripts.*;
import funkin.states.options.OptionsState;

import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.transition.FlxTransitionableState;
import flixel.util.FlxStringUtil;

class ShamblesPause extends MusicBeatSubstate
{
	var grpMenuShit:FlxTypedGroup<FlxText> = new FlxTypedGroup<FlxText>();

	var menuItems:Array<String> = ['Continue', 'Replay Recording', 'Settings', 'Exit'];
	var curSelected:Int = 0;
	var curTime:Float = Math.max(0, Conductor.songPosition);
	
	public static var instance:ShamblesPause;

	public var canDoShit:Bool = false;

	var gameplay:CameraSprite;
	var bg:FlxSprite;
	var screen:FlxSprite;
	var screenlight:FlxSprite;
	var scanline:FlxBackdrop;

	var skipTimeText:FlxText;
	var skipTimeTracker:FlxText;
	
	final STARTING_SCALE = 1.73;
	final STARTING_Y = 38;
	final GAMEPLAY_SCALE = 0.58;
	final GAMEPLAY_Y = -22;

	var twntime:Float = 0.5;
	var twnease = FlxEase.quartOut;
	var leavetwnease = FlxEase.quartIn;

	var pauseMusic:FlxSound;
	var pauseMusicLemotif:FlxSound;
 
	var easterEggTimer:FlxTimer;

	var black:FunkinSprite;
	
	
	override function create()
	{
		var cam:FlxCamera = CameraUtil.lastCamera;
		
		instance = this;
		initStateScript();
		cameras = [cam];

		if (PlayState.chartingMode #if debug || true #end)
		{
			var shit:Int = 2;
			if (PlayState.chartingMode)
			{
				menuItems.insert(shit, 'Leave Charting');
				shit++;
			}
			
			var num:Int = 0;
			if (!PlayState.instance.startingSong)
			{
				num = 1;
				menuItems.insert(shit, 'Skip Time');
			}
			menuItems.insert(shit + num, 'End Song');
			menuItems.insert(shit + num, 'Toggle Practice');
			menuItems.insert(shit + num, 'Toggle Autoplay');
		}

		gameplay = new CameraSprite([PlayState.instance.camGame, PlayState.instance.camHUD], FlxG.width, FlxG.height);
		gameplay.live = false;
		gameplay.antialiasing = ClientPrefs.globalAntialiasing;
		gameplay.screenCenter();
		gameplay.grab();

		bg = new FlxSprite().loadGraphic(Paths.image("ui/pause/bg"));
		bg.antialiasing = ClientPrefs.globalAntialiasing;
		bg.screenCenter();
		bg.scale.set(STARTING_SCALE, STARTING_SCALE);
		bg.y = STARTING_Y;

		scanline = new FlxBackdrop(Paths.image("ui/pause/scanline"), Y);
		scanline.antialiasing = ClientPrefs.globalAntialiasing;
		scanline.screenCenter(X);
		scanline.scale.set(STARTING_SCALE, STARTING_SCALE);
		scanline.velocity.y = -10;
		scanline.alpha = 0;
		scanline.blend = MULTIPLY;

		screen = new FlxSprite().loadGraphic(Paths.image("ui/pause/screen"));
		screen.antialiasing = ClientPrefs.globalAntialiasing;
		screen.blend = ADD;
		screen.alpha = 0;
		screen.screenCenter();
		screen.scale.set(STARTING_SCALE, STARTING_SCALE);
		screen.y = STARTING_Y;

		screenlight = new FlxSprite().loadGraphic(Paths.image("ui/pause/screenlight"));
		screenlight.antialiasing = ClientPrefs.globalAntialiasing;
		screenlight.blend = ADD;
		screenlight.alpha = 0;
		screenlight.screenCenter();
		screenlight.scale.set(STARTING_SCALE, STARTING_SCALE);
		screenlight.y = STARTING_Y;

		black = new FunkinSprite();
		black.loadAtlas("ui/pause/PauseBlackEasterEgg");
		black.anim.addBySymbol("entry", "anims/entry", 24, false);
		black.anim.addBySymbol("idleBreathe", "anims/breathing", 24, true);
		black.addOffset("entry", 0, 0);
		black.addOffset("idleBreathe", -23, -3);
		black.playAnim("entry", true);
		black.scale.set(0.6,0.6);
		black.updateHitbox();
		black.screenCenter(X);
		black.useRenderTexture = true;
		black.blend = SCREEN;
		black.x -= 40;
		black.y = 40;
		black.visible = false;

		black.animation.onFinish.add(function(anim:String){
			if(anim == "entry")
				black.playAnim("idleBreathe");
		});
		
		add(gameplay);
		add(black);
		add(grpMenuShit);
		add(scanline);
		add(screen);
		add(bg);
		add(screenlight);

		FlxTween.tween(bg.scale, {x:1,y:1}, twntime, {ease: twnease});
		FlxTween.tween(screen.scale, {x:1,y:1}, twntime, {ease: twnease});
		FlxTween.tween(screenlight.scale, {x:1,y:1}, twntime, {ease: twnease});
		FlxTween.tween(scanline.scale, {x:1,y:1}, twntime, {ease: twnease});

		FlxTween.tween(bg, {y:0}, twntime, {ease: twnease});
		FlxTween.tween(screen, {y:0}, twntime, {ease: twnease});
		FlxTween.tween(screenlight, {y:0}, twntime, {ease: twnease});

		FlxTween.tween(screen, {alpha:0.6}, twntime, {ease: twnease});
		FlxTween.tween(screenlight, {alpha:0.6}, twntime, {ease: twnease});
		FlxTween.tween(scanline, {alpha:0.2}, twntime, {ease: twnease});

		FlxTween.num(FlxG.width, FlxG.width * GAMEPLAY_SCALE, twntime, {ease:twnease}, spriteSize.bind(gameplay));

		FlxTween.tween(gameplay, {y:GAMEPLAY_Y}, twntime, {ease: twnease});

		new FlxTimer().start(twntime, function(tmr:FlxTimer)
        {
            makePauseOptions();
        }, 1);

		var path:String = "pause/"+Paths.sanitize(PlayState.SONG.song);

		pauseMusic = new FlxSound();
		pauseMusic.loadEmbedded(Paths.music(path+"/normal"), true, true);
		pauseMusic.volume = 0;
		pauseMusic.fadeIn(10, 0, 0.5);
		pauseMusic.play(false);
		FlxG.sound.list.add(pauseMusic);

		pauseMusicLemotif = new FlxSound();
		pauseMusicLemotif.loadEmbedded(Paths.music(path+"/lemotif"), true, true);
		pauseMusicLemotif.volume = 0;
		pauseMusicLemotif.play(false);
		FlxG.sound.list.add(pauseMusicLemotif);

		easterEggTimer = new FlxTimer().start(FlxG.random.float(30, 60), function(tmr:FlxTimer)
        {
            funnyBlackEasterEgg();
        }, 1);
		
		super.create();
		
		scriptGroup.call('onCreatePost', []);
	}

	function funnyBlackEasterEgg()
	{
		pauseMusicLemotif.fadeIn(3, 0, 0.5);
		pauseMusic.fadeOut(3);
		black.visible = true;
		black.playAnim("entry");
	}

	function makePauseOptions()
	{
		canDoShit = true;

		var spaceHeight:Float = 396;
		var itemStartingY:Float = 140;
		var totalItemsHeight:Float = 40 * menuItems.length;

		itemStartingY = 140 + (spaceHeight - totalItemsHeight) / 2;

		for(num => item in menuItems)
		{
			var leText:FlxText = new FlxText(0, 0, 0, item);
			leText.setFormat(Paths.font("codename.ttf"), 35, FlxColor.WHITE, LEFT, OUTLINE, FlxColor.BLACK);
			grpMenuShit.add(leText);
			leText.alpha = 0.6;
			leText.setPosition(285, itemStartingY + (40 * num));

			if (item == 'Skip Time')
			{
				skipTimeText = new FlxText(0, 0, 0, '', 64);
				skipTimeText.setFormat(Paths.font("codename.ttf"), 35, FlxColor.WHITE, LEFT, OUTLINE, FlxColor.BLACK);
				skipTimeText.scrollFactor.set();
				skipTimeTracker = leText;
				add(skipTimeText);
				
				updateSkipTextStuff();
				updateSkipTimeText();
			}
		}

		changeSelection(0);
	}

	var holdTime:Float = 0;

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (skipTimeText != null && skipTimeTracker != null) updateSkipTextStuff();

		if(screenlight != null && ClientPrefs.flashing)
		{
			if(FlxG.random.bool(screenlight.visible? 40 : 60))
				screenlight.visible = !screenlight.visible;
		}

		if(canDoShit)
		{
			if(controls.BACK)
			{
				canDoShit = false;
				closeDaThing();
				return;
			}

			if (controls.UI_UP_P)
			{
				changeSelection(-1);
			}
			if (controls.UI_DOWN_P)
			{
				changeSelection(1);
			}

			var daSelected:String = menuItems[curSelected];
			switch (daSelected)
			{
				case 'Skip Time':
					if (controls.UI_LEFT_P)
					{
						FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
						curTime -= 1000;
						holdTime = 0;
					}
					if (controls.UI_RIGHT_P)
					{
						FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
						curTime += 1000;
						holdTime = 0;
					}
					
					if (controls.UI_LEFT || controls.UI_RIGHT)
					{
						holdTime += elapsed;
						if (holdTime > 0.5)
						{
							curTime += 45000 * elapsed * (controls.UI_LEFT ? -1 : 1);
						}
						var maxLength = PlayState.instance?.audio.inst?.length ?? 0.0;
						
						if (curTime >= maxLength) curTime -= maxLength;
						else if (curTime < 0) curTime += maxLength;
						updateSkipTimeText();
					}
			}

			if (controls.ACCEPT)
			{
				if(daSelected.toLowerCase() != "toggle autoplay" && daSelected.toLowerCase() != "toggle practice")
				{
					canDoShit = false;
					grpMenuShit.forEach(function(item:FlxText){
					FlxTween.tween(item, {alpha:0}, twntime / 2, {ease: leavetwnease});
				});
				}
				switch (daSelected.toLowerCase())
				{
					case "continue":
						closeDaThing();
					case 'toggle practice':
						PlayState.instance.practiceMode = !PlayState.instance.practiceMode;
						PlayState.changedDifficulty = true;
					case "replay recording":
						restartSong();
					case "leave charting":
						restartSong();
						PlayState.chartingMode = false;
					case 'end song':
						close();
						PlayState.instance.finishSong(true);
					case 'skip time':
						if (curTime < Conductor.songPosition)
						{
							PlayState.startOnTime = curTime;
							restartSong(true);
						}
						else
						{
							if (curTime != Conductor.songPosition)
							{
								new FlxTimer().start(twntime, function(tmr:FlxTimer)
								{
									PlayState.instance.clearNotesBefore(curTime);
									PlayState.instance.setSongTime(curTime);
								}, 1);
							}
							closeDaThing();
						}
					case 'toggle autoplay':
						PlayState.instance.cpuControlled = !PlayState.instance.cpuControlled;
						PlayState.changedDifficulty = true;
						PlayState.instance.botplayTxt.visible = PlayState.instance.cpuControlled;
						PlayState.instance.botplayTxt.alpha = 1;
					case 'settings':
						toOptions();
					case "exit":
						returnToMain();
				}
			}
		}
	}
	
	public function returnToMain()
	{
		if (scriptGroup.call('onExit', []) != ScriptConstants.STOP_FUNC)
		{
			PlayState.deathCounter = 0;
			PlayState.seenCutscene = false;
			MainMenuState.queuedSubstate = new ServersState(true);
			FlxG.switchState(() -> new MainMenuState());
			CoolUtil.cancelMusicFadeTween();
			FunkinSound.playMusic(Paths.music('freakyMenu'));
			PlayState.changedDifficulty = false;
			PlayState.chartingMode = false;
		}
	}
	
	public function toOptions()
	{
		if (scriptGroup.call('onOptions', []) != ScriptConstants.STOP_FUNC)
		{
			PlayState.instance.paused = true;
			PlayState.instance.audio.volume = 0;
			FlxG.switchState(() -> new OptionsState());
			@:privateAccess
			{
				if (pauseMusic._sound != null)
				{
					FunkinSound.playMusic(pauseMusic._sound, 0);
					FlxTween.tween(FlxG.sound.music, {volume: 0.5}, 0.7);
				}
			}
			
			OptionsState.onPlayState = true;
		}
	}
	
	public function restartSong(noTrans:Bool = false)
	{
		if (scriptGroup.call('onRestart', []) != ScriptConstants.STOP_FUNC)
		{
			PlayState.instance.paused = true;
			FlxG.sound.music.volume = 0;
			PlayState.instance.audio.volume = 0;
			
			if (noTrans)
			{
				FlxTransitionableState.skipNextTransOut = true;
			}
			
			FlxG.resetState();
		}
	}
	
	override function destroy()
	{
		scriptGroup.call('onDestroy', []);

		if(easterEggTimer != null)
			easterEggTimer.cancel();
		if(pauseMusic.fadeTween != null)
			pauseMusic.fadeTween.cancel();
		if(pauseMusicLemotif.fadeTween != null)
			pauseMusicLemotif.fadeTween.cancel();
		pauseMusic.destroy();
		pauseMusicLemotif.destroy();
		
		super.destroy();
	}
	
	function changeSelection(change:Int = 0):Void
	{
		curSelected = FlxMath.wrap(curSelected + change, 0, menuItems.length - 1);
		
		var ret = scriptGroup.call('onChangeSelection', [curSelected]);
		
		if (ret != ScriptConstants.STOP_FUNC)
		{
			FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);

			for (num => item in grpMenuShit.members)
			{
				item.alpha = 0.6;
				if (num == curSelected)
				{
					item.alpha = 1;
				}
			}
		}
	}

	function updateSkipTextStuff()
	{
		if (skipTimeText == null || skipTimeTracker == null) return;
		
		skipTimeText.x = skipTimeTracker.x + (skipTimeTracker?.width ?? 0) + 15;
		skipTimeText.y = skipTimeTracker.y;
		skipTimeText.visible = (skipTimeTracker.alpha == 1);
	}
	
	function updateSkipTimeText()
	{
		final audioLength = PlayState.instance?.audio.inst?.length ?? 0.0;
		skipTimeText.text = FlxStringUtil.formatTime(Math.max(0, Math.floor(curTime / 1000)), false)
			+ ' / '
			+ FlxStringUtil.formatTime(Math.max(0, Math.floor(audioLength / 1000)), false);
	}

	function spriteSize(spr:FlxSprite, v:Float)
	{
		spr.setGraphicSize(Std.int(v));
	}

	function closeDaThing()
	{
		FlxTween.tween(bg.scale, {x:STARTING_SCALE,y:STARTING_SCALE}, twntime, {ease: leavetwnease});
		FlxTween.tween(screen.scale, {x:STARTING_SCALE,y:STARTING_SCALE}, twntime, {ease: leavetwnease});
		FlxTween.tween(screenlight.scale, {x:STARTING_SCALE,y:STARTING_SCALE}, twntime, {ease: leavetwnease});
		FlxTween.tween(scanline.scale, {x:STARTING_SCALE,y:STARTING_SCALE}, twntime, {ease: leavetwnease});
		FlxTween.tween(black.scale, {x:STARTING_SCALE,y:STARTING_SCALE}, twntime, {ease: leavetwnease});

		FlxTween.tween(bg, {y:STARTING_Y}, twntime, {ease: leavetwnease});
		FlxTween.tween(screen, {y:STARTING_Y}, twntime, {ease: leavetwnease});
		FlxTween.tween(screenlight, {y:STARTING_Y}, twntime, {ease: leavetwnease});
		//FlxTween.tween(black, {y:STARTING_Y + 40}, twntime, {ease: leavetwnease});

		FlxTween.tween(screen, {alpha:0}, twntime, {ease: leavetwnease});
		FlxTween.tween(screenlight, {alpha:0}, twntime, {ease: leavetwnease});
		FlxTween.tween(scanline, {alpha:0}, twntime, {ease: leavetwnease});
		FlxTween.tween(black, {alpha:0}, twntime, {ease: leavetwnease});

		FlxTween.num(FlxG.width * GAMEPLAY_SCALE, FlxG.width, twntime, {ease:leavetwnease}, spriteSize.bind(gameplay));
		FlxTween.tween(gameplay, {y:0}, twntime, {ease: leavetwnease});

		new FlxTimer().start(twntime, function(tmr:FlxTimer)
        {
            close();
        }, 1);
	}
}
