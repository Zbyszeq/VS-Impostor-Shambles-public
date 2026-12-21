package funkin.objects;

import haxe.Json;

import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;

import funkin.game.IUiSprite;

/**
 * One frame of a JSON icon.
 */
typedef HealthIconFrameData =
{
	var image:String;
	@:optional var offsets:Array<Float>;
}

typedef HealthIconData =
{

	@:optional var folder:String;
	var frames:Array<HealthIconFrameData>;
	@:optional var offsets:Array<Float>;
	@:optional var scale:Float;
	@:optional var antialiasing:Bool;
	@:optional var flipX:Bool;
}

@:nullSafety
class HealthIcon extends FlxSprite implements IUiSprite
{

	public var sprTracker:Null<FlxSprite> = null;
	
	public var sprOffsets(default, null):FlxPoint = FlxPoint.get(10, -30);
	

	public var characterName(default, null):String = '';
	

	public var baseScale(default, null):Float = 1;
	
	@:allow(funkin.states.editors.ChartEditorState)
	var updateOffset:Bool = true;
	
	var iconOffsets:Array<Float> = [0, 0];
	
	var frameOffsets:Array<{x:Float, y:Float}> = [];
	
	var globalOffset:{x:Float, y:Float} = {x: 0, y: 0};
	
	var lastFrameIndex:Int = -1;
	
	var isPlayer:Bool = false;
	
	public var frameCount(default, set):Int = 2;
	
	public var alphaMultipler(default, set):Float = 1;
	
	function set_alphaMultipler(v:Float):Float
	{
		alphaMultipler = FlxMath.bound(v, 0, 1);
		set_alpha(alpha);
		return alphaMultipler;
	}
	
	override function set_alpha(v:Float)
	{
		v = FlxMath.bound(v, 0, 1);
		v *= alphaMultipler;
		return super.set_alpha(v);
	}
	
	public function set_frameCount(value:Int)
	{
		frameCount = value;
		changeIcon(characterName, true);
		
		return value;
	}
	
	public var updateFrames:Bool = true;
	
	public function new(char:String = 'bf', isPlayer:Bool = false)
	{
		super();
		this.isPlayer = isPlayer;
		changeIcon(char);
	}
	
	override function update(elapsed:Float):Void
	{
		super.update(elapsed);
		
		syncFrameOffset();
		
		if (sprTracker != null) setPosition(sprTracker.x + sprTracker.width + sprOffsets.x, sprTracker.y + sprOffsets.y);
	}
	
	public function changeIcon(char:String, forced:Bool = false):HealthIcon
	{
		if (this.characterName == char && !forced) return this;
		
		this.characterName = char;
		
		// Clear anything the previous icon could have left behind
		scale.set(1, 1);
		baseScale = 1;
		frameOffsets = [];
		globalOffset = {x: 0, y: 0};
		lastFrameIndex = -1;
		
		if (!loadJsonIcon(char)) loadSheetIcon(char);
		
		return this;
	}
	
	function loadJsonIcon(char:String):Bool
	{
		final iconsDir:String = '${Paths.UI_PREFIX}icons';
		final jsonPath:String = 'images/$iconsDir/$char.json';
		if (!Paths.fileExists(jsonPath)) return false;
		
		var data:Null<HealthIconData> = null;
		try
		{
			data = Json.parse(Paths.getTextFromFile(jsonPath));
		}
		catch (e)
		{
			trace('Failed to parse icon JSON "$jsonPath": $e');
			return false;
		}
		
		if (data == null || data.frames == null || data.frames.length == 0)
		{
			trace('Icon JSON "$jsonPath" has no frames');
			return false;
		}
		
		final folder:String = data.folder != null ? data.folder : char;
		
		final graphics:Array<FlxGraphic> = [];
		final offsets:Array<{x:Float, y:Float}> = [];
		for (frameData in data.frames)
		{
			final key:String = '$iconsDir/$folder/${frameData.image}';
			if (!Paths.fileExists('images/$key.png'))
			{
				trace('Icon JSON "$jsonPath" is missing image "images/$key.png"');
				return false;
			}
			
			final graphic = Paths.image(key, null, false);
			if (graphic == null) return false;
			graphics.push(graphic);
			
			final o = frameData.offsets;
			offsets.push({
				x: (o != null && o.length > 0) ? o[0] : 0,
				y: (o != null && o.length > 1) ? o[1] : 0
			});
		}
		
		final atlas = new FlxAtlasFrames(graphics[0]);
		for (graphic in graphics)
			atlas.pushFrame(graphic.imageFrame.frame.copyTo());
		frames = atlas;
		
		final indices:Array<Int> = [for (i in 0...graphics.length) i];
		animation.add(char, indices, 0, false, isPlayer);
		animation.play(char);
		
		baseScale = (data.scale != null && data.scale > 0) ? data.scale : 1;
		scale.set(baseScale, baseScale);
		
		antialiasing = (data.antialiasing != false) && !char.endsWith('-pixel') && ClientPrefs.globalAntialiasing;

		flipX = (data.flipX != null)? data.flipX : false;
		
		final g = data.offsets;
		globalOffset = {
			x: (g != null && g.length > 0) ? g[0] : 0,
			y: (g != null && g.length > 1) ? g[1] : 0
		};
		
		frameOffsets = offsets;
		syncFrameOffset(true);
		
		return true;
	}
	
	function loadSheetIcon(char:String):Void
	{
		var name:String = '${Paths.UI_PREFIX}icons/$char';
		if (!Paths.fileExists('images/' + name + '.png')) name = '${Paths.UI_PREFIX}icons/icon-' + char; // Older versions of psych engine's support
		if (!Paths.fileExists('images/' + name + '.png')) name = '${Paths.UI_PREFIX}icons/icon-face'; // Prevents crash from missing icon
		if (!Paths.fileExists('images/' + name + '.png')) name = 'UI/icons/icon-face'; // ultimate fallback incase icon-face doesnt exist in ur custom UI folder
		
		final graphic = Paths.image(name, null, false);
		
		loadGraphic(graphic, true, Math.floor(graphic.width / frameCount), Math.floor(graphic.height));
		iconOffsets[0] = (width - 150) / 2;
		iconOffsets[1] = (width - 150) / 2;
		updateHitbox();
		
		var c = [];
		for (i in 0...frameCount)
			c.push(i);
			
		animation.add(char, c, 0, false, isPlayer);
		animation.play(char); // i do plan on adding more functionality to icons at a later date
		
		antialiasing = char.endsWith('-pixel') ? false : ClientPrefs.globalAntialiasing;
	}
	
	function syncFrameOffset(force:Bool = false):Void
	{
		if (frameOffsets.length == 0) return;
		
		final index:Int = animation.frameIndex;
		if (!force && index == lastFrameIndex) return;
		lastFrameIndex = index;
		
		final frameOffset = frameOffsets[Std.int(Math.max(0, Math.min(index, frameOffsets.length - 1)))];
		

		iconOffsets[0] = (frameWidth - 150) / 2 - (globalOffset.x + frameOffset.x);
		iconOffsets[1] = (frameHeight - 150) / 2 - (globalOffset.y + frameOffset.y);
		updateHitbox();
	}
	
	override function updateHitbox()
	{
		super.updateHitbox();
		
		if (updateOffset)
		{
			offset.x = iconOffsets[0];
			offset.y = iconOffsets[1];
		}
	}
	
	override function destroy()
	{
		sprOffsets = FlxDestroyUtil.put(sprOffsets);
		super.destroy();
	}
	

	public inline function updateIconAnim(health:Float):Void
	{
		if (!updateFrames) return;
		
		// Clamped so an icon with a single frame doesn't ask for a frame that doesn't exist
		animation.frameIndex = Std.int(Math.min(health < 0.2 ? 1 : 0, frames.numFrames - 1));
		syncFrameOffset();
	}
}
