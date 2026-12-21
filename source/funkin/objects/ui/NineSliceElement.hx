package funkin.objects.ui;

import flixel.group.FlxSpriteGroup;

class NineSliceElement extends FlxSpriteGroup
{
	public var tl:FlxSprite;
	public var tr:FlxSprite;
	public var bl:FlxSprite;
	public var br:FlxSprite;

	public var t:FlxSprite;
	public var b:FlxSprite;
	public var l:FlxSprite;
	public var r:FlxSprite;

	public var c:FlxSprite;

    public var assetPath:String = "";
    
    public var elementParts:Array<FlxSprite>;

    public var elementScale:Float = 1;
    static inline var SLICE_SCALE:Float = 2;

    public var swagWidth:Int;
    public var swagHeight:Int;

    public function new(x:Float, y:Float, daWidth:Int, daHeight:Int, path:String)
    {
        super(x, y);
        this.width = daWidth;
		this.height = daHeight;
        this.swagWidth = daWidth;
        this.swagHeight = daHeight;
        this.assetPath = path;

        tl = new FlxSprite().loadGraphic(Paths.image(path+"/tl"));
        tl.antialiasing = ClientPrefs.globalAntialiasing;
		tr = new FlxSprite().loadGraphic(Paths.image(path+"/tr"));
        tr.antialiasing = ClientPrefs.globalAntialiasing;
		bl = new FlxSprite().loadGraphic(Paths.image(path+"/bl"));
        bl.antialiasing = ClientPrefs.globalAntialiasing;
		br = new FlxSprite().loadGraphic(Paths.image(path+"/br"));
        br.antialiasing = ClientPrefs.globalAntialiasing;

		t = new FlxSprite().loadGraphic(Paths.image(path+"/t"));
        t.antialiasing = ClientPrefs.globalAntialiasing;
		b = new FlxSprite().loadGraphic(Paths.image(path+"/b"));
        b.antialiasing = ClientPrefs.globalAntialiasing;
		l = new FlxSprite().loadGraphic(Paths.image(path+"/l"));
        l.antialiasing = ClientPrefs.globalAntialiasing;
		r = new FlxSprite().loadGraphic(Paths.image(path+"/r"));
        r.antialiasing = ClientPrefs.globalAntialiasing;

		c = new FlxSprite().loadGraphic(Paths.image(path+"/c"));
        c.antialiasing = ClientPrefs.globalAntialiasing;

        add(c);

        add(tl);
        add(tr);
        add(bl);
        add(br);
        add(t);
        add(b);
        add(l);
        add(r);

        elementParts = this.members.copy();

        resize(swagWidth, swagHeight);
    }

    public function changePath(newPath:String)
    {
        if(this.assetPath == newPath)
            return;
        this.assetPath = newPath;
        tl.loadGraphic(Paths.image(newPath+"/tl"));
        tr.loadGraphic(Paths.image(newPath+"/tr"));
        bl.loadGraphic(Paths.image(newPath+"/bl"));
        br.loadGraphic(Paths.image(newPath+"/br"));
        t.loadGraphic(Paths.image(newPath+"/t"));
        l.loadGraphic(Paths.image(newPath+"/l"));
        b.loadGraphic(Paths.image(newPath+"/b"));
        r.loadGraphic(Paths.image(newPath+"/r"));
        c.loadGraphic(Paths.image(newPath+"/c"));

        resize(Std.int(swagWidth), Std.int(swagHeight));
    }

    public function scaleElements(daScale:Float)
    {
        this.elementScale = daScale;
        resize(Std.int(swagWidth), Std.int(swagHeight));
    }

    public function resize(daWidth:Int, daHeight:Int)
    {
        swagWidth = daWidth;
        swagHeight = daHeight;

        final s:Float = elementScale * SLICE_SCALE;

        tl.scale.set(s, s);
        tl.updateHitbox();
        tl.setPosition(0, 0);
        tr.scale.set(s, s);
        tr.updateHitbox();
        tr.setPosition(swagWidth - tr.width, 0);
        bl.scale.set(s, s);
        bl.updateHitbox();
        bl.setPosition(0, swagHeight - bl.height);
        br.scale.set(s, s);
        br.updateHitbox();
        br.setPosition(swagWidth - br.width, swagHeight - br.height);

        t.scale.set(s, s);
        t.updateHitbox();
        t.setPosition(tl.width, 0);
        t.setGraphicSize(swagWidth - tl.width - tr.width, t.height);
        t.updateHitbox();
        b.scale.set(s, s);
        b.updateHitbox();
        b.setPosition(bl.width, swagHeight - b.height);
        b.setGraphicSize(swagWidth - bl.width - br.width, b.height);
        b.updateHitbox();
        l.scale.set(s, s);
        l.updateHitbox();
        l.setPosition(0, tl.height);
        l.setGraphicSize(l.width, swagHeight - tl.height - bl.height);
        l.updateHitbox();
        r.scale.set(s, s);
        r.updateHitbox();
        r.setPosition(swagWidth - r.width, tr.height);
        r.setGraphicSize(r.width, swagHeight - tr.height - br.height);
        r.updateHitbox();

        c.setPosition(l.width, t.height);
        c.setGraphicSize(swagWidth - l.width - r.width, swagHeight - t.height - b.height);
        c.updateHitbox();

        for(member in elementParts)
        {
            member.x += this.x;
            member.y += this.y;
        }
    }
}