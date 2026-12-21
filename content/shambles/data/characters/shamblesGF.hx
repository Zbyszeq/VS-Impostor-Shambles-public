import funkin.objects.FunkinSprite;

var dance:Bool = false;
var danceSuffix:String = "Left";
var lookSuffix:String = "left";
var lastMustHit:Bool = false;
var pendingLook:String = null;
var cheered:Bool = false;
var speakerThingy:FunkinSprite;
final CHEER_AFTER_NOTES_HIT = 25;

function onCreatePost()
{
	speakerThingy = new FunkinSprite(gf.x - 120, gf.y + 50);
	speakerThingy.loadAtlas("characters/ShamblesGF");
	speakerThingy.anim.addBySymbol("bop", "GFanims/speaker instance", 24, false);
	addBehindGF(speakerThingy);
	
	speakerThingy.playAnim("bop", true);
	speakerThingy.update(0);
	
	gfDance();
}


function onSongStart()
{
	lastMustHit = mustHitSection;
}

function onCountdownTick()
{
	gfDance();
}

function onBeatHit()
{
	if (mustHitSection != lastMustHit)
	{
		if (mustHitSection) pendingLook = "right";
		else pendingLook = "left";
		
		if (lookSuffix == pendingLook) pendingLook = null;
	}
	
	gfDance();
	lastMustHit = mustHitSection;
}

function goodNoteHit(note)
{
	if (!note.isSustainNote)
	{
		if (combo == CHEER_AFTER_NOTES_HIT)
		{
			gf.playAnim("cheer", true);
			cheered = true;
		}
	}
}

function noteMiss(note)
{
	if (cheered)
	{
		cheered = false;
		gf.playAnim("sadge", true);
	}
}

function gfDance()
{
	speakerThingy.playAnim("bop", true);
	
	dance = !dance;
	if (dance) danceSuffix = "Left";
	else danceSuffix = "Right";
	
	if (pendingLook != null)
	{
		if (gf.getAnimName() != "cheer" && gf.getAnimName() != "sadge") playLookAnim();
		else if (gf.isAnimFinished()) playLookAnim();
		
		lookSuffix = pendingLook;
		pendingLook = null;
		return;
	}
	if (gf.getAnimName() != "cheer" && gf.getAnimName() != "sadge") playDanceAnim();
	else if (gf.isAnimFinished()) playDanceAnim();
}

function playLookAnim()
{
	gf.playAnim("dance" + danceSuffix + "-look-" + pendingLook);
}

function playDanceAnim()
{
	gf.playAnim("dance" + danceSuffix + "-" + lookSuffix);
}
