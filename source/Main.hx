package;

import funkin.utils.WindowUtil;

import openfl.Lib;
import openfl.display.Sprite;
import openfl.display.BlendMode;
import openfl.display.StageScaleMode;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;
import openfl.utils.Assets;

import flixel.FlxG;
import flixel.FlxGame;
import flixel.input.keyboard.FlxKey;

import funkin.backend.DebugDisplay;

@:nullSafety(Strict)
class Main extends Sprite
{
	public static final PSYCH_VERSION:String = '0.5.2h';
	public static final NMV_VERSION:String = '1.0';
	public static final FUNKIN_VERSION:String = '0.2.7';

	public static var isFinalBuild:Bool = true;

	/**
	 * The "not final" watermark, kept so `onResize` can reposition it.
	 */
	static var watermark:Null<TextField> = null;

	/**
	 * Whether the window is kept at `windowAspectRatio` while it's being resized.
	 * 
	 * Fullscreen and maximized windows are left alone, the scale mode letterboxes those.
	 */
	public static var lockWindowAspectRatio:Bool = true;

	/**
	 * The width / height the window is kept at.
	 */
	public static var windowAspectRatio:Float = 16 / 9;

	// the last windowed size we saw, used to tell which side the user is dragging
	static var lastWindowWidth:Int = 0;
	static var lastWindowHeight:Int = 0;
	
	public static final startMeta =
		{
			width: 1280,
			height: 720,
			fps: 60,
			skipSplash: #if debug true #else false #end,
			startFullScreen: false,
			initialState: funkin.states.TitleState
		};
		
	static function __init__()
	{
		funkin.utils.MacroUtil.haxeVersionEnforcement();
		
		openfl.utils._internal.Log.level = openfl.utils._internal.Log.LogLevel.INFO;
	}
	
	public static function main():Void
	{
		Lib.current.addChild(new Main());
	}
	
	public function new()
	{
		super();
		
		#if (CRASH_HANDLER && !debug)
		funkin.backend.CrashHandler.init();
		#end
		
		initHaxeUI();
		
		WindowUtil.resetWindow();
		
		// load save data before creating FlxGame
		ClientPrefs.loadDefaultKeys();
		ClientPrefs.tryBindingSave('shambles');
		
		addChild(new funkin.backend.FunkinGame(startMeta.width, startMeta.height, Init, startMeta.fps, startMeta.fps, true, startMeta.startFullScreen));
		
		// prevent accept button when alt+enter is pressed
		FlxG.stage.addEventListener(openfl.events.KeyboardEvent.KEY_DOWN, (e) -> {
			if (e.keyCode == FlxKey.ENTER && e.altKey) e.stopImmediatePropagation();
		}, false, 100);
		
		DebugDisplay.init();
		
		FlxG.signals.gameResized.add(onResize);

		// not added right here: `Paths` / the asset system aren't ready while the constructor is still running
		FlxG.signals.postStateSwitch.addOnce(addWatermark);
		
		#if DISABLE_TRACES
		haxe.Log.trace = (v:Dynamic, ?infos:haxe.PosInfos) -> {}
		#end
		
	}
	
	@:access(flixel.FlxCamera)
	static function onResize(w:Int, h:Int)
	{
		keepWindowAspectRatio(w, h);
		
		final scale:Float = Math.max(1, Math.min(w / FlxG.width, h / FlxG.height));
		
		if (FlxG.cameras != null)
		{
			for (i in FlxG.cameras.list)
			{
				if (i != null && i.filters != null) resetSpriteCache(i.flashSprite);
			}
		}
		
		if (FlxG.game != null)
		{
			resetSpriteCache(FlxG.game);
		}

		positionWatermark(w, h);
	}
	
	/**
	 * Snaps the window back to `windowAspectRatio` after it was resized.
	 * 
	 * The size is snapped to whole multiples of the ratio's smallest pixel step (16x9 for 16:9). Any other size can't be exactly
	 * 16:9 in whole pixels, and the game floors its own size to fit the window, so it would leave a 1 pixel gap on one side.
	 * 
	 * Follows whichever side the user dragged more: dragging the width changes the height, and the other way around.
	 */
	static function keepWindowAspectRatio(w:Int, h:Int):Void
	{
		final window = FlxG.stage.window;
		
		// nothing to enforce here, and we don't want to remember these sizes either
		if (window.fullscreen || window.maximized) return;
		
		final prevW:Int = lastWindowWidth;
		final prevH:Int = lastWindowHeight;
		lastWindowWidth = w;
		lastWindowHeight = h;
		
		if (!lockWindowAspectRatio || windowAspectRatio <= 0) return;
		
		// the smallest whole pixel size with exactly this ratio: 16 x 9 for 16:9.
		// (a ratio with no such size falls back to 1 pixel of height, the best that can be done)
		var stepW:Float = windowAspectRatio;
		var stepH:Float = 1;
		for (i in 1...100)
		{
			final candidate:Float = i * windowAspectRatio;
			if (Math.abs(candidate - Math.round(candidate)) < 0.0001)
			{
				stepW = Math.round(candidate);
				stepH = i;
				break;
			}
		}
		
		// the first event has nothing to compare against, so the width wins then
		final heightDriven:Bool = prevW > 0 && Math.abs(h - prevH) > Math.abs(w - prevW);
		
		// how many steps the dragged side is closest to, without going past the monitor
		var steps:Int = Math.round(heightDriven ? h / stepH : w / stepW);
		final maxSteps:Int = Std.int(Math.min(WindowUtil.monitorResolutionWidth / stepW, WindowUtil.monitorResolutionHeight / stepH));
		steps = Std.int(Math.max(1, Math.min(steps, maxSteps)));
		
		final newW:Int = Math.round(steps * stepW);
		final newH:Int = Math.round(steps * stepH);
		
		// already there, this is also what stops the resize below from looping
		if (newW == w && newH == h) return;
		
		lastWindowWidth = newW;
		lastWindowHeight = newH;
		
		window.resize(newW, newH);
	}

	@:nullSafety(Off)
	public static function resetSpriteCache(sprite:Sprite):Void
	{
		if (sprite == null) return;
		@:privateAccess
		{
			sprite.__cacheBitmap = null;
			sprite.__cacheBitmapData = null;
		}
	}
	
	/**
	 * Draws a faint "not final" watermark in the bottom right corner of the window.
	 * 
	 * Skipped when `isFinalBuild` is true (checked when this runs, so anything that sets it during startup is respected).
	 */
	function addWatermark():Void
	{
		if (isFinalBuild || watermark != null) return;

		// a missing / unloadable font shouldn't be able to take the whole game down, fall back to the default font
		var fontName:String = '_sans';
		try
		{
			final fontPath:String = Paths.font('sus.ttf');
			if (Assets.exists(fontPath, FONT)) fontName = Assets.getFont(fontPath).fontName;
			else trace('watermark font not found: $fontPath');
		}
		catch (e:Dynamic)
		{
			trace('watermark font failed to load: $e');
		}

		final format = new TextFormat();
		format.font = fontName;
		format.size = 50;
		format.color = 0xFFFFFF;
		format.align = TextFormatAlign.RIGHT;

		final tf = new TextField();
		tf.defaultTextFormat = format;
		tf.text = 'prototype - this build is not final';
		tf.selectable = false;
		tf.mouseEnabled = false;
		tf.blendMode = BlendMode.ADD;
		tf.alpha = 0.2;
		tf.width = 800;
		tf.height = 50;

		watermark = tf;
		addChild(tf);

		positionWatermark(Lib.current.stage.stageWidth, Lib.current.stage.stageHeight);
	}

	static function positionWatermark(w:Int, h:Int):Void
	{
		final tf = watermark;
		if (tf == null) return;

		tf.x = w - tf.width - 10;
		tf.y = h - tf.height - 10;
	}

	function initHaxeUI():Void
	{
		#if haxeui_core
		haxe.ui.Toolkit.init();
		haxe.ui.Toolkit.theme = 'dark';
		haxe.ui.Toolkit.autoScale = false;
		haxe.ui.focus.FocusManager.instance.autoFocus = false;
		haxe.ui.tooltips.ToolTipManager.defaultDelay = 200;
		#end
	}
}
