package funkin.objects;

import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;

import extensions.funkincrew.graphics.framebuffer.FixedBitmapData;

using extensions.funkincrew.graphics.framebuffer.BitmapDataUtil;

/**
 * A sprite that shows what one or more cameras look like, shaders and filters included.
 * 
 * With several cameras they are stamped onto one picture in order, the first one at the bottom and the last one on top,
 * like they'd stack on screen. A camera with an opaque `bgColor` (the game camera's default black) hides what's below it.
 * 
 * It shows the cameras' last finished frame, so it runs one frame behind.
 * 
 * Don't draw it on a camera it mirrors, it would end up showing itself (a trail effect).
 * 
 * The picture is in screen space: a camera that's offset or bigger than the screen is drawn where it appears on screen,
 * so a `FlxG.width` x `FlxG.height` picture is what the player sees of those cameras.
 * 
 * ```haxe
 * var mirror = new CameraSprite([camGame, camHUD]); // game + HUD, stamped in that order
 * mirror.cameras = [camOther]; // any camera that isn't one of the mirrored ones
 * mirror.setGraphicSize(320, 180);
 * mirror.updateHitbox();
 * add(mirror);
 * ```
 */
@:keep @:access(flixel.FlxCamera)
class CameraSprite extends FlxSprite
{
	/**
	 * The cameras being mirrored, drawn in order: the first one at the bottom, the last one on top.
	 * 
	 * Cameras that no longer exist are skipped.
	 */
	public var source:Array<FlxCamera>;
	
	/**
	 * Whether the sprite refreshes itself every frame.
	 * 
	 * If `false`, call `grab` whenever you want a new picture (a screenshot, basically).
	 */
	public var live:Bool = true;
	
	/**
	 * Whether the cameras' shaders / filters are part of the picture.
	 */
	public var includeShaders:Bool = true;
	
	final bitmap:FixedBitmapData;
	
	/**
	 * @param source The cameras to mirror, bottom to top.
	 * @param width Width of the picture, defaults to the game's width.
	 * @param height Height of the picture, defaults to the game's height.
	 */
	public function new(source:Array<FlxCamera>, ?width:Int, ?height:Int)
	{
		super();
		
		this.source = source;
		
		bitmap = FixedBitmapData.create(width ?? FlxG.width, height ?? FlxG.height);
		loadGraphic(FlxGraphic.fromBitmapData(bitmap, false, null, false));
	}
	
	override function update(elapsed:Float):Void
	{
		if (live) grab();
		
		super.update(elapsed);
	}
	
	/**
	 * Redraws the sprite from the cameras' last finished frame.
	 * 
	 * Call it from update or after drawing, never in the middle of the draw phase, the cameras are still empty then.
	 */
	public function grab():Void
	{
		final cams:Array<FlxCamera> = [for (cam in source) if (cam != null && cam.exists) cam];
		if (cams.length == 0) return;
		
		// `false`: don't render the cameras again, they have already rendered this frame's content.
		// cameras with filters (camera.addShader) are drawn through their flash sprite, which is what carries them
		bitmap.drawCameraScreens(cams, includeShaders, false);
	}
}
