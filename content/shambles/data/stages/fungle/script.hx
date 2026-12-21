import flixel.group.FlxTypedGroup;

var bg_scale:Float = 0.74;

var stageBoppers:FlxTypedGroup = new FlxTypedGroup();
var fgBoppers:FlxTypedGroup = new FlxTypedGroup();

var overlay_add:FunkinSprite;
var overlay_overlay:FunkinSprite;
var overlay_overlay2:FunkinSprite;

var arley;
var catcher;
var moro;
var tawny;
var marceline;

function onLoad()
{
    var bg_sky:FunkinSprite = new FunkinSprite(-400,-150).loadGraphic(getOvergrownBgPart("bg_goddamnthesun"));
    bg_sky.scale.set(bg_scale, bg_scale);
    bg_sky.updateHitbox();
    bg_sky.scrollFactor.set(0.6,0.6);
    bg_sky.antialiasing = ClientPrefs.globalAntialiasing;

    var bg_ground:FunkinSprite = new FunkinSprite().loadGraphic(getOvergrownBgPart("bg_ground"));
    bg_ground.scale.set(bg_scale, bg_scale);
    bg_ground.updateHitbox();
    bg_ground.antialiasing = ClientPrefs.globalAntialiasing;

    var bg_main3:FunkinSprite = new FunkinSprite().loadGraphic(getOvergrownBgPart("bg_main3"));
    bg_main3.scale.set(bg_scale, bg_scale);
    bg_main3.updateHitbox();
    bg_main3.antialiasing = ClientPrefs.globalAntialiasing;

    var bg_main2:FunkinSprite = new FunkinSprite().loadGraphic(getOvergrownBgPart("bg_main2"));
    bg_main2.scale.set(bg_scale, bg_scale);
    bg_main2.updateHitbox();
    bg_main2.scrollFactor.set(0.9,1);
    bg_main2.x -= 40;
    bg_main2.antialiasing = ClientPrefs.globalAntialiasing;

    var bg_main1:FunkinSprite = new FunkinSprite().loadGraphic(getOvergrownBgPart("bg_main1"));
    bg_main1.scale.set(bg_scale, bg_scale);
    bg_main1.updateHitbox();
    bg_main1.antialiasing = ClientPrefs.globalAntialiasing;

    var bg_main4:FunkinSprite = new FunkinSprite().loadGraphic(getOvergrownBgPart("bg_main4"));
    bg_main4.scale.set(bg_scale, bg_scale);
    bg_main4.updateHitbox();
    bg_main4.antialiasing = ClientPrefs.globalAntialiasing;

    overlay_add = new FunkinSprite(-400,-150).loadGraphic(getOvergrownBgPart("overlay_add"));
    overlay_add.scale.set(bg_scale * 1.2, bg_scale);
    overlay_add.updateHitbox();
    overlay_add.scrollFactor.set(0.6,0.6);
    overlay_add.blend = BlendMode.ADD;
    overlay_add.antialiasing = ClientPrefs.globalAntialiasing;

    overlay_overlay = new FunkinSprite(-400,-150).loadGraphic(getOvergrownBgPart("overlay_overlay"));
    overlay_overlay.scale.set(bg_scale * 1.2, bg_scale);
    overlay_overlay.updateHitbox();
    overlay_overlay.scrollFactor.set(0.6,0.6);
    overlay_overlay.blend = BlendMode.OVERLAY;
    overlay_overlay.antialiasing = ClientPrefs.globalAntialiasing;
    overlay_overlay.alpha = 0.6;

    overlay_overlay2 = new FunkinSprite(-400,-150).loadGraphic(getOvergrownBgPart("overlay_overlay2"));
    overlay_overlay2.scale.set(bg_scale * 1.2, bg_scale);
    overlay_overlay2.updateHitbox();
    overlay_overlay2.scrollFactor.set(0.6,0.6);
    overlay_overlay2.blend = BlendMode.OVERLAY;
    overlay_overlay2.antialiasing = ClientPrefs.globalAntialiasing;
    overlay_overlay2.alpha = 0.6;

    arley = new FunkinSprite(1760, 590);
    arley.setFrames(Paths.getSparrowAtlas("stages/overgrown/crew/Arley"));
    arley.addAnimByPrefix("idle", "bop instance", 24, false);
    arley.playAnim('idle');
    arley.scale.set(0.85,0.85);
    arley.antialiasing = ClientPrefs.globalAntialiasing;
    stageBoppers.add(arley);
    arley.visible = false;

    marceline = new FunkinSprite(480, 560);
    marceline.loadAtlas("stages/overgrown/crew/Marceline");
    marceline.addAnimByPrefix("idle", "anims/bop instance", 24, false);
    marceline.addAnimByPrefix("idle-crewmate", "anims/bop ohshit instance", 24, false);
    marceline.addAnimByPrefix("idle-sweat", "anims/bop sweating instance", 24, false);
    marceline.addAnimByPrefix("holy fuck", "anims/holy fuck instance", 24, false);
    marceline.addAnimByPrefix("walk", "anims/walking instance", 24, true);
    marceline.playAnim('idle');

    marceline.addOffset("idle", 0, 0);
    marceline.addOffset("idle-crewmate", 0, 0);
    marceline.addOffset("idle-sweat", 0, 0);
    marceline.addOffset("holy fuck", -5, 14);
    marceline.addOffset("walk", -6, 18);

    marceline.antialiasing = ClientPrefs.globalAntialiasing;
    marceline.scale.set(0.9,0.9);
    marceline.updateHitbox();
    stageBoppers.add(marceline);
    marceline.visible = false;


    catcher = new FunkinSprite(2060, 840);
    catcher.setFrames(Paths.getSparrowAtlas("stages/overgrown/crew/Catcher"));
    catcher.addAnimByPrefix("idle", "bop instance", 24, false);
    catcher.playAnim('idle');
    catcher.antialiasing = ClientPrefs.globalAntialiasing;
    catcher.scrollFactor.set(1.3,1);
    fgBoppers.add(catcher);
    catcher.visible = false;

    moro = new FunkinSprite(2050, 880);
    moro.setFrames(Paths.getSparrowAtlas("stages/overgrown/crew/Moro"));
    moro.addAnimByPrefix("idle", "bop instance", 24, false);
    moro.addAnimByPrefix("walk", "le walk instance", 24, true);
    moro.playAnim('idle');
    moro.antialiasing = ClientPrefs.globalAntialiasing;
    moro.scrollFactor.set(1.3,1);
    fgBoppers.add(moro);
    moro.visible = false;

    tawny = new FunkinSprite(80, 930);
    tawny.setFrames(Paths.getSparrowAtlas("stages/overgrown/crew/Tawny"));
    tawny.addAnimByPrefix("idle", "bop instance", 24, false);
    tawny.playAnim('idle');
    tawny.antialiasing = ClientPrefs.globalAntialiasing;
    tawny.scrollFactor.set(1.3,1);
    fgBoppers.add(tawny);
    tawny.visible = false;


    add(bg_sky);
    add(bg_ground);
    add(bg_main3);
    add(bg_main2);
    add(bg_main1);
    add(stageBoppers);
    add(bg_main4);
}

function onCreatePost()
{
    var fg_leaves:FunkinSprite = new FunkinSprite(0, -100).loadGraphic(getOvergrownBgPart("fg_leaves"));
    fg_leaves.scale.set(bg_scale, bg_scale);
    fg_leaves.updateHitbox();
    fg_leaves.scrollFactor.set(1.2,1);
    fg_leaves.x += 100;
    fg_leaves.antialiasing = ClientPrefs.globalAntialiasing;


    add(fg_leaves);
    add(fgBoppers);

    add(overlay_add);
    add(overlay_overlay);
    add(overlay_overlay2);
}

function moroStartWalking(time:Float)
{
    moro.y += 60;
    moro.playAnim("walk", true);
    FlxTween.tween(moro, {x:-500}, getTimeForBeats(time), {ease:FlxEase.linear, onComplete:function(){
        moro.visible = false;
    }});
}

function marcelineStartWalking(time:Float)
{
    marceline.setPosition(-400, 560);
    marceline.visible = true;
    marceline.playAnim("walk", true);
    FlxTween.tween(marceline, {x:480}, getTimeForBeats(time), {ease:FlxEase.linear, onComplete:function(){
        marceline.playAnim("idle", true);
    }});
}

function catcherEnter(time:Float)
{
    catcher.visible = true;
    catcher.x += 150;
    catcher.y += 200;
    FlxTween.tween(catcher, {x:2000, y:780}, getTimeForBeats(time), {ease:FlxEase.cubeOut});
}


function onBeatHit()
{
    if(curBeat%2==0)
    {
        stageBoppers.forEach(function(bopper:FlxSprite){
            if(StringTools.startsWith(bopper.getAnimName(), "idle"))
                bopper.playAnim(bopper.getAnimName(), true);
        });
        fgBoppers.forEach(function(bopper:FlxSprite){
            if(bopper.getAnimName() == "idle")
                bopper.playAnim("idle", true);
        });

        if(marceline.getAnimName() == "holy fuck" && marceline.isAnimFinished())
        {
            marceline.playAnim("idle-crewmate");
        }
    }

    switch(curBeat)
    {
        case 40:
            moro.visible = true;
        case 77:
            marcelineStartWalking(24);
        case 123:
            marceline.playAnim("holy fuck");
        case 124:
            moroStartWalking(32);
        case 207:
            arley.visible = true;
        case 239:
            tawny.visible = true;
        case 240:
            marceline.playAnim("idle-sweat");
        case 250:
            catcher.visible = true;
        case 436:
            boyfriend.playAnimForDuration("hey", 999, true);
            gf.playAnimForDuration("cheer", 999, true);
            dad.playAnimForDuration("cheer", 999, true);
            getVar("melanie").playAnimForDuration("cheer", 999, true);
        default:
            //nuthin'
    }
}

function getTimeForBeats(beats:Float)
{
    return (Conductor.crotchet / 1000) * beats / playbackRate;
}

function getOvergrownBgPart(part:String)
{
    return Paths.image("stages/overgrown/"+part);
}