import funkin.data.CharacterData.CharacterParser;

var singAnimations:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];
var melanie:Character;
var melanieIcon:HealthIcon;
final MELANIE_POS = [670, 800];

var lastHitNote:Note;

function onLoad()
{
    melanie = new Character();
    melanie.loadFile(CharacterParser.fetchInfo("melanie"));
    setVar("melanie", melanie);
}

function onCreatePost()
{
    melanie.x = MELANIE_POS[0];
    melanie.y = MELANIE_POS[1];

    addBehindDad(melanie);

    //strum adjustments
    playFields.members[2].singers = [];
    playFields.members[2].owner = melanie;
    playFields.members[2].isPlayer = false;
    playFields.members[2].playerControls = false;

    playFields.members[2].visible = false;
    playFields.members[2].splashLayer.visible = false;//garr

    scripts.call("addCameraCharacter", [melanie, "opponent"]);
    
    melanieIcon= new HealthIcon(melanie.healthIcon, false);
    melanieIcon.y = FlxG.height * (!ClientPrefs.downScroll ? 0.89 : 0.11) - 75;
    melanieIcon.visible = !ClientPrefs.hideHud;
    melanieIcon.baseScale = 0;
    melanieIcon.scale.set(0, 0);
    melanieIcon.angle = 45;
    melanieIcon.alphaMultipler = ClientPrefs.healthBarAlpha;
    playHUD.leftIcons.insert(0,melanieIcon);
}

function onSpawnNote(note)
{
    if(note.lane == 2)
        note.visible = false;
}

var colors = {r:[65, 80, 207],g:[47, 36, 99],b:[194, 217, 248]};

function opponentNoteHit(note)
{
    if(note.noteType == "both sing")
    {
        var colors = {r:[139, 92, 156],g:[189, 165, 210],b:[88, 49, 124]};
        if((lastHitNote != null && note.noteType != lastHitNote.noteType && !note.isSustainNote) || lastHitNote == null)
        {
            setIconSize(melanieIcon, 0.9);
            setIconSize(playHUD.iconopp, 0.9);
            playHUD.changeHealthBarColors(colors.r, null, [colors.g, colors.b]);
        }
    }
    else if(note.noteType == "melanie sing")
    {
        var colors = {r:[65, 80, 207],g:[194, 217, 248],b:[47, 36, 99]};

        if((lastHitNote != null && note.noteType != lastHitNote.noteType && !note.isSustainNote) || lastHitNote == null)
        {
            setIconSize(melanieIcon, 1);
            setIconSize(playHUD.iconopp, 0);
            playHUD.changeHealthBarColors(colors.r, null, [colors.g, colors.b]);
        }
    }
    else if(note.noteType == "")
    {
        if(lastHitNote != null && note.noteType != lastHitNote.noteType && !note.isSustainNote)
        {
            setIconSize(melanieIcon, 0);
            setIconSize(playHUD.iconopp, 1);
            playHUD.changeHealthBarColorsAutoDetect();
        }
    }

    lastHitNote = note;
}

function setIconSize(icon:HealthIcon, size:Float)
{
    FlxTween.cancelTweensOf(icon);
    FlxTween.tween(icon, {baseScale: size, angle: size == 0 ? 45 : 0}, 0.5, {ease: FlxEase.sineInOut});
}

function onUpdate()
{
    if(StringTools.startsWith(melanie.getAnimName(), 'sing'))
        playHUD.overrideOpponentSinging(true);
    else
        playHUD.overrideOpponentSinging(null);
}

function onCountdownTick(tick)
{
    characterBopper(tick);
}


function onBeatHit()
{
    characterBopper(curBeat);
}

function characterBopper(beat:Int)
{
    if (melanie != null && beat % melanie.danceEveryNumBeats == 0 && !StringTools.startsWith(melanie.getAnimName(), 'sing') && !melanie.stunned)
        melanie.dance();
}