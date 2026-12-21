package funkin.states.extrastuff;

import flixel.addons.display.FlxBackdrop;
import flixel.group.FlxGroup.FlxTypedGroup;

enum Directions
{
	LEFT;
	RIGHT;
	DOWN;
	UP;
}

class BGStars extends FlxTypedGroup<FlxBackdrop>
{

	public static var stars:BGStars;
	public static var allowDestroy:Bool = false;

	private var nullvoid:FlxBackdrop;
	private var stars1:FlxBackdrop;
	private var stars2:FlxBackdrop;


	public var direction(default, set):Directions = LEFT;

	function set_direction(dir:Directions)
	{
		switch(dir)
		{
			case LEFT:
				nullvoid.velocity.x = -10;
				stars1.velocity.x = -30;
				stars2.velocity.x = -45;

				nullvoid.velocity.y = 0;
				stars1.velocity.y = 0;
				stars2.velocity.y = 0;
			case RIGHT:
				nullvoid.velocity.x = 10;
				stars1.velocity.x = 30;
				stars2.velocity.x = 45;

				nullvoid.velocity.y = 0;
				stars1.velocity.y = 0;
				stars2.velocity.y = 0;
			case UP:
				nullvoid.velocity.x = 0;
				stars1.velocity.x = 0;
				stars2.velocity.x = 0;

				nullvoid.velocity.y = -10;
				stars1.velocity.y = -30;
				stars2.velocity.y = -45;
			case DOWN:
				nullvoid.velocity.x = 0;
				stars1.velocity.x = 0;
				stars2.velocity.x = 0;

				nullvoid.velocity.y = 10;
				stars1.velocity.y = 30;
				stars2.velocity.y = 45;
		}
		return dir;
	}
	
	public function new()
	{
		super();
		nullvoid = new FlxBackdrop(Paths.image("ui/menus/nullvoid"));
		nullvoid.scale.set(0.54, 0.54);
		nullvoid.antialiasing = ClientPrefs.globalAntialiasing;
		nullvoid.updateHitbox();
		nullvoid.y = 0;
		nullvoid.x = 0;
		nullvoid.scrollFactor.set(0,0);

		stars1 = new FlxBackdrop(Paths.image("ui/menus/stars1"));
		stars1.scale.set(0.27, 0.27);
		stars1.antialiasing = ClientPrefs.globalAntialiasing;
		stars1.updateHitbox();
		stars1.y = 0;
		stars1.x = 0;
		stars1.scrollFactor.set(0,0);
		
		stars2 = new FlxBackdrop(Paths.image("ui/menus/stars2"));
		stars2.scale.set(0.27, 0.27);
		stars2.antialiasing = ClientPrefs.globalAntialiasing;
		stars2.updateHitbox();
		stars2.y = 0;
		stars2.x = 0;
		stars2.scrollFactor.set(0,0);
		
		FunkinAssets.cache.currentTrackedGraphics.addPermanentKey("content/shambles/images/ui/menus/stars1.png");
		FunkinAssets.cache.currentTrackedGraphics.addPermanentKey("content/shambles/images/ui/menus/stars2.png");
		FunkinAssets.cache.currentTrackedGraphics.addPermanentKey("content/shambles/images/ui/menus/nullvoid.png");
		
		add(nullvoid);
		add(stars2);
		add(stars1);
		
		stars = this;
	}
	
	public static function get():BGStars
	{
		if (stars == null) stars = new BGStars();
		return stars;
	}

	public function dir(dir:Directions):BGStars
	{
		direction = dir;
		return stars;//return self for chaining
	}
	
	override function destroy()
	{
		if (allowDestroy) super.destroy(); // DO NOT GET RID OF MY STARS FLIXEL >:((((
	}
}