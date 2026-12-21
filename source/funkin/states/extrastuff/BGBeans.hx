package funkin.states.extrastuff;

import haxe.Json;

import flixel.group.FlxGroup.FlxTypedGroup;

class BGBeans extends FlxTypedGroup<SillyBean>
{
	public static var beans:BGBeans;
	public static var allowDestroy:Bool = false;
	public static var jsonData:Dynamic;
	public static var beanList:Array<String> = [];
	public static var presentBeans:Array<String> = [];
	public static final DEADZONE = 350;
	
	public static final USE_ALTERNATE_SPAWNING:Bool = true;
	
	public function new()
	{
		super();
		
		beans = this;
	}
	
	override function destroy()
	{
		if (allowDestroy) super.destroy();
	}
	
	public static function get():BGBeans
	{
		if (beans == null) beans = new BGBeans();
		
		return beans;
	}
	
	public static function addBean(leX, leY, ?leBean:String)
	{
		if (beans != null)
		{
			beans.add(new SillyBean(leX, leY, leBean));
		}
	}
	
	public static function readJSONBeans()
	{
		beanList = [];
		var plainText = Paths.getTextFromFile("images/ui/menus/fliers.json");
		try
		{
			jsonData = Json.parse(plainText);
			
			for (i in 0...jsonData.fliers.length)
			{
				beanList.push(jsonData.fliers[i].name);
			}
		}
		catch (e:Dynamic)
		{
			trace("Error while parsing fliers JSON! u sure it's correct?");
		}
	}
	
	public static function getRandomAvailableBeanIndex():Int
	{
		var candidates:Array<Int> = [];
		var weights:Array<Float> = [];
		
		for (i in 0...jsonData.fliers.length)
		{
			var bean = jsonData.fliers[i];
			
			if (!presentBeans.contains(bean.name))
			{
				candidates.push(i);
				
				weights.push(Reflect.hasField(bean, "weight") ? bean.weight : 1);
			}
		}
		
		if (candidates.length == 0) return 0;
		
		return candidates[FlxG.random.weightedPick(weights)];
	}
	
	static var newBeanIn:Float = FlxG.random.float(4.5, 8.2);
	
	override function update(elapsed:Float)
	{
		if (USE_ALTERNATE_SPAWNING)
		{
			newBeanIn -= elapsed;
			
			if (newBeanIn <= 0)
			{
				newBeanIn = FlxG.random.float(4.5, 8.2);
				
				var newBean:SillyBean = new SillyBean(0, 0);
				newBean.x = FlxG.width + 50;
				newBean.y = newBean.velocity.y > 0 ? FlxG.random.int(-50, Std.int(FlxG.height / 2) - 50) : FlxG.random.int(Std.int(FlxG.height / 2) + 50, FlxG.height + 50);
				beans.add(newBean);
			}
		}
		
		beans.forEach(function(bean:SillyBean) {
			if (bean.x < -DEADZONE || bean.y < -DEADZONE || bean.y > FlxG.height + DEADZONE)
			{
				presentBeans.remove(bean.name);
				beans.remove(bean);
				bean.destroy();
				
				if (!USE_ALTERNATE_SPAWNING)
				{
					var newBean:SillyBean = new SillyBean(0, 0);
					newBean.x = FlxG.width + 50;
					newBean.y = newBean.velocity.y > 0 ? FlxG.random.int(-50, Std.int(FlxG.height / 2) - 50) : FlxG.random.int(Std.int(FlxG.height / 2) + 50, FlxG.height + 50);
					beans.add(newBean);
				}
				// trace("made a new bean");
			}
		});
		super.update(elapsed);
	}
}

class SillyBean extends FlxSprite
{
	public var name:String;
	public var filename:String;
	public var lifetime:Float;
	
	public function new(x, y, ?bean:String = null)
	{
		super(x, y);
		
		var wackyIndex:Int = 0;
		
		if (bean == null)
		{
			wackyIndex = BGBeans.getRandomAvailableBeanIndex();
			bean = BGBeans.jsonData.fliers[wackyIndex].name;
			
			BGBeans.presentBeans.push(bean);
		}
		else
		{
			wackyIndex = BGBeans.beanList.indexOf(bean);
		}
		
		var beanData:Dynamic = BGBeans.jsonData.fliers[wackyIndex];
		
		this.name = bean;
		this.filename = "ui/menus/" + beanData.file;
		
		loadGraphic(Paths.image(this.filename));
		FunkinAssets.cache.currentTrackedGraphics.addPermanentKey("content/shambles/images/" + this.filename + ".png");
		antialiasing = ClientPrefs.globalAntialiasing;
		velocity.x = FlxG.random.float(-beanData.velocity.x.min, -beanData.velocity.x.max);
		velocity.y = FlxG.random.float(beanData.velocity.y.min, beanData.velocity.y.max);
		
		angle = FlxG.random.int(1, 360);
		
		if (FlxG.random.bool()) velocity.y *= -1;
		angularVelocity = FlxG.random.float(beanData.spin.min, beanData.spin.max);
		if (FlxG.random.bool()) angularVelocity *= -1;
		
		if (Reflect.hasField(beanData, "scale"))
		{
			scale.set(beanData.scale.x, beanData.scale.y);
			updateHitbox();
		}
	}
	
	override function update(elapsed:Float)
	{
		this.lifetime += elapsed;
		super.update(elapsed);
	}
}
