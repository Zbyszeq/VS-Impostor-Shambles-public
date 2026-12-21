import flixel.FlxObject;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import funkin.game.shaders.AdjustColor;
import openfl.filters.ShaderFilter;

// ------------------------------------------------------------------ settings

/**
 * Everything you can tweak lives in this one object.
 * 
 * It's shared as "cameraSettings", so other scripts can read it or change it while the song is running,
 * every value is read live.
 * 
 * To stop the camera from following a side, empty its character list: setCameraCharacters('bf', [])
 */
var settings = {
    boyfriendOffsets: [20, 20], // how far the camera pushes towards the sung direction, x then y
    opponentOffsets: [20, 20],

    // offsets the camera further based on the current zoom, adjust to taste
    boyfriendZoomOffsets: [0, 0],
    opponentZoomOffsets: [0, 0],

    // the minimal zoom your stage can take, this one is important so don't forget to set it!
    // also try to set the characters' camera offsets to look right at this zoom, the script is built around that
    smallestPossibleZoom: 1,

    // how the camera travels between two points
    followSpeed: 2.4, // how quickly the camera closes in (scaled by cameraSpeed and playbackRate, 2.4 matches the engine's own follow)
    arcAngle: 20 // bends the path by this many degrees. 0 = straight line, 20 bulges ~13% of the distance travelled, 30 ~20%
};



// ------------------------------------------------------------------ state

// internal values, not worth exposing as settings
var arcMinJump = 120; // the arc direction is only re-picked when the target jumps further than this, so sing offsets don't flip it
var expandGameBy = 500; // makes the camera bigger than the screen so rotating doesn't reveal its edges, leave this alone

var followPoint:FlxObject;

var camTargetX = 1100;
var camTargetY = 500;
var singOffsetX = 0.0;
var singOffsetY = 0.0;
var tweenOffsetX = 0.0;
var tweenOffsetY = 0.0;

var lastTargetX = 1100;
var lastTargetY = 500;
var arcSign = -1; // -1 / 1, picked so the path always bulges upwards

var camBfTurn = true;
var zoomTween = null; // the running "cam zoom" tween, the zoom doesn't settle back to the default while it's going

// every character the camera can follow on each side, the first one has priority when several are singing
// (boyfriend / the opponent are added on create, see addCameraCharacter() for extra ones)
var bfChars = [];
var opponentChars = [];
var bfListSet = false; // true once a script has set that side's list itself (setCameraCharacters), so the defaults don't override it
var opponentListSet = false;
var lastBfSinger = null;
var lastOpponentSinger = null;

var camOnForcedPos = false;
var forcedX = 1100;
var forcedY = 500;
var camPosTween = null; // the running "follow pos" tween, while it's going the follow point sits exactly on it
var camTweenPos = {x: 0.0, y: 0.0}; // what the tween moves

var stageZoom = 1.05;
var baseCameraSpeed = 1.0;
var gameAngle = {angle: 0.0};

var adjustColor = null;
var colorValues = {hue: 0.0, saturation: 0.0};

// ------------------------------------------------------------------ callbacks

function onLoad()
{
    setVar('cameraSettings', settings);
}

function onCreatePost()
{
    stageZoom = defaultCamZoom;
    baseCameraSpeed = cameraSpeed;

    followPoint = new FlxObject(0, 0, 1, 1);
    FlxG.camera.follow(followPoint);

    // the main characters go first, anything another script added before this ran stays after them
    if (!bfListSet && bfChars.indexOf(boyfriend) == -1) bfChars.insert(0, boyfriend);
    if (!opponentListSet && opponentChars.indexOf(dad) == -1) opponentChars.insert(0, dad);

    applyViewport();

    // start on the first target instead of (0, 0)
    updateTarget();
    followPoint.setPosition(camTargetX, camTargetY);
    lastTargetX = camTargetX;
    lastTargetY = camTargetY;
    FlxG.camera.snapToTarget();
}

function onUpdate(elapsed:Float)
{
    var cam = FlxG.camera;

    // zoom settles back to the default zoom, unless a "cam zoom" event is tweening it
    if (zoomTween == null)
        cam.zoom = decay(cam.zoom, defaultCamZoom, 3.125 * camZoomingDecay * cameraSpeed * playbackRate, elapsed);

    updateTarget();

    cam.angle = gameAngle.angle;

    if (adjustColor != null)
    {
        adjustColor.hue = colorValues.hue;
        adjustColor.saturation = colorValues.saturation;
    }

    moveFollowPoint(elapsed);
}

function onUpdatePost(elapsed:Float)
{
    camZooming = false; // the zoom is handled above, keep the engine's version off
    applyViewport();
}

function onSectionHit()
{
    if(zoomTween == null)FlxG.camera.zoom = defaultCamZoom + 0.02;
}

function onEvent(name:String, v1:String, v2:String)
{
    var tweenArgs = v2.split(',');
    var time = toNumber(tweenArgs[0]);
    var ease = tweenArgs.length > 1 ? StringTools.trim(tweenArgs[1]) : '';
    var tweenValid = !Math.isNaN(time) && time >= 0 && (time == 0 || ease != '');

    if (name == 'Camera Zoom')
    {
        if (!disableEngineZoomEvent) return;

        var zoom = toNumber(v1);

        if (Math.isNaN(zoom) || !tweenValid) zoomTo(stageZoom, 0);
        else zoomTo(zoom, time / playbackRate, ease);
    }
    else if (name == 'Camera Follow Position')
    {
        var pos = v1.split(',');
        var x = pos.length > 1 ? toNumber(pos[0]) : Math.NaN;
        var y = pos.length > 1 ? toNumber(pos[1]) : Math.NaN;

        if (camPosTween != null)
        {
            camPosTween.cancel();
            camPosTween = null;
        }

        if (Math.isNaN(x) || Math.isNaN(y) || !tweenValid)
        {
            camOnForcedPos = false;
            return;
        }

        forcedX = x;
        forcedY = y;
        camOnForcedPos = true;

        if (time <= 0)
        {
            updateTarget();
            followPoint.setPosition(camTargetX, camTargetY);
            lastTargetX = camTargetX;
            lastTargetY = camTargetY;
            FlxG.camera.snapToTarget();
        }
        else
        {
            camTweenPos.x = followPoint.x;
            camTweenPos.y = followPoint.y;
            tweenOffsetX = 0;
            tweenOffsetY = 0;

            camPosTween = FlxTween.tween(camTweenPos, {x: x, y: y}, time / playbackRate, {
                ease: CoolUtil.getEaseFromString(ease),
                onComplete: function(t) camPosTween = null
            });
        }
    }
    else if (name == 'Camera Speed')
    {
        var speed = toNumber(v1);

        FlxTween.cancelTweensOf(PlayState.instance, ['cameraSpeed']);

        if (Math.isNaN(speed) || speed < 0) cameraSpeed = baseCameraSpeed;
        else FlxTween.tween(PlayState.instance, {cameraSpeed: speed}, 1, {ease: FlxEase.sineInOut});
    }
    else if (name == 'Camera Angle')
    {
        var args = v1.split(',');
        var angle = toNumber(args[0]);
        var camName = args.length > 1 ? StringTools.trim(args[1]).toLowerCase() : '';
        var cam = camName == 'camgame' ? camGame : (camName == 'camhud' ? camHUD : (camName == 'camother' ? camOther : null));
        var reset = cam == null || Math.isNaN(angle) || !tweenValid;
        var targets = cam == null ? [camGame, camHUD, camOther] : [cam];

        if (reset) angle = 0;

        for (target in targets)
        {
            var holder = target == camGame ? gameAngle : target;

            FlxTween.cancelTweensOf(holder, ['angle']);

            if (reset || time <= 0) holder.angle = angle;
            else FlxTween.tween(holder, {angle: angle}, time / playbackRate, {ease: CoolUtil.getEaseFromString(ease)});
        }
    }
    else if (name == 'Camera Saturation Shift' || name == 'Camera Hue Shift')
    {
        var isHue = name == 'Camera Hue Shift';
        var prop = isHue ? 'hue' : 'saturation';
        var value = toNumber(v1);
        var reset = Math.isNaN(value) || !tweenValid;

        if (adjustColor == null)
        {
            adjustColor = new AdjustColor();
            FlxG.camera.filters = [new ShaderFilter(adjustColor.shader)];
        }

        value = reset ? 0 : Math.max(0, Math.min(isHue ? 180 : 100, value));

        FlxTween.cancelTweensOf(colorValues, [prop]);

        if (reset || time <= 0) Reflect.setField(colorValues, prop, value);
        else FlxTween.tween(colorValues, isHue ? {hue: value} : {saturation: value}, time / playbackRate, {ease: CoolUtil.getEaseFromString(ease)});
    }
}

// ------------------------------------------------------------------ calling this from your own code

/**
 * Adds a character the camera can follow on a side, handy for extra characters.
 * 
 * Each side keeps a list (boyfriend and the opponent are in them by default) and the camera follows the first
 * character in it that's singing, so the order is the priority.
 * 
 * addCameraCharacter(extraDad, 'opponent'); // lowest priority
 * addCameraCharacter(extraBf, 'bf', 0);     // highest priority, ahead of boyfriend
 * 
 * @param char The character to add.
 * @param side `'bf'` / `'boyfriend'` or `'opponent'` / `'dad'`.
 * @param index Where in the list to put it, 0 is the top priority. Defaults to the end.
 */
function addCameraCharacter(char, side:String, ?index:Int)
{
    var list = getCharList(side);
    if (list == null || char == null || list.indexOf(char) != -1) return;

    if (index == null || index < 0 || index >= list.length) list.push(char);
    else list.insert(index, char);
}

/**
 * Removes a character from whichever list it's in.
 */
function removeCameraCharacter(char)
{
    bfChars.remove(char);
    opponentChars.remove(char);

    if (lastBfSinger == char) lastBfSinger = null;
    if (lastOpponentSinger == char) lastOpponentSinger = null;
}

/**
 * Replaces a side's whole list, the order is the priority.
 * 
 * setCameraCharacters('opponent', [dad, extraDad]);
 * setCameraCharacters('bf', []); // empty list = the camera ignores that side entirely
 */
function setCameraCharacters(side:String, chars)
{
    var list = getCharList(side);
    if (list == null) return;

    if (list == bfChars) bfListSet = true;
    else opponentListSet = true;

    var wanted = chars.copy();
    list.splice(0, list.length);
    for (c in wanted)
        if (c != null && list.indexOf(c) == -1) list.push(c);
}

/**
 * Tweens the camera zoom to `zoom` over `duration` seconds, then makes it the new default zoom.
 * This is what the "cam zoom" event calls. A new zoom replaces the one that's still running.
 * 
 * zoomTo(1.2, 2, 'cubeOut');
 * 
 * @param zoom The zoom to end up at.
 * @param duration In seconds, 0 or less sets it instantly.
 * @param ease Name of a FlxEase function (any capitalization), linear if empty or unknown.
 */
function zoomTo(zoom:Float, duration:Float, ?ease:String)
{
    if (zoomTween != null)
    {
        zoomTween.cancel();
        zoomTween = null;
    }

    if (duration <= 0)
    {
        FlxG.camera.zoom = zoom;
        defaultCamZoom = zoom;
        return;
    }

    zoomTween = FlxTween.tween(FlxG.camera, {zoom: zoom}, duration, {
        ease: CoolUtil.getEaseFromString(ease),
        onComplete: function(t)
        {
            zoomTween = null;
            defaultCamZoom = zoom;
        }
    });
}

// ------------------------------------------------------------------ camera logic

/**
 * Works out where the camera wants to be (camTargetX / camTargetY).
 */
function updateTarget()
{
    var section = PlayState.SONG.notes[curSection];
    if (section != null) camBfTurn = section.mustHitSection;

    var isBf = camBfTurn;

    // the first character on this side that's singing gets the camera
    var list = isBf ? bfChars : opponentChars;
    var char = null;
    var dir = -1;
    for (c in list)
    {
        var d = getSingDir(c);
        if (d != -1)
        {
            char = c;
            dir = d;
            break;
        }
    }

    if (char != null)
    {
        if (isBf) lastBfSinger = char;
        else lastOpponentSinger = char;
    }
    else
    {
        // nobody's singing, stay on whoever sang last (if they're still in the list), otherwise the first character
        var last = isBf ? lastBfSinger : lastOpponentSinger;
        if (last != null && list.indexOf(last) != -1) char = last;
        else if (list.length > 0) char = list[0];
    }

    if (char == null) return; // empty list, this side is left alone

    var offsets = isBf ? settings.boyfriendOffsets : settings.opponentOffsets;

    // direction currently being sung (0 left, 1 down, 2 up, 3 right)
    var dirX = 0;
    var dirY = 0;
    if (dir == 0) dirX = -1;
    else if (dir == 3) dirX = 1;
    else if (dir == 1) dirY = 1;
    else if (dir == 2) dirY = -1;

    var baseX = 0.0;
    var baseY = 0.0;

    if (camOnForcedPos)
    {
        baseX = forcedX;
        baseY = forcedY;
    }
    else
    {
        var midX = char.x + char.width * 0.5;
        var midY = char.y + char.height * 0.5;

        if (isBf)
        {
            baseX = (midX - 100) - char.cameraPosition[0] + boyfriendCameraOffset[0];
            baseY = (midY - 100) + char.cameraPosition[1] + boyfriendCameraOffset[1];
        }
        else
        {
            baseX = (midX + 150) + char.cameraPosition[0] + opponentCameraOffset[0];
            baseY = (midY - 100) + char.cameraPosition[1] + opponentCameraOffset[1];
        }

        // push further based on how zoomed in the camera is
        var zoomOffsets = isBf ? settings.boyfriendZoomOffsets : settings.opponentZoomOffsets;
        var zoomDelta = FlxG.camera.zoom - settings.smallestPossibleZoom;
        baseX += zoomOffsets[0] * zoomDelta;
        baseY += zoomOffsets[1] * zoomDelta;
    }

    singOffsetX = dirX * offsets[0];
    singOffsetY = dirY * offsets[1];

    camTargetX = baseX + singOffsetX;
    camTargetY = baseY + singOffsetY;
}

/**
 * Moves the follow point towards the target along an arc.
 * 
 * Every frame the point covers a fraction of the remaining distance (the usual smooth follow),
 * except that step is rotated by `settings.arcAngle`, so the path curves instead of running straight.
 * It keeps no path of its own, so the target can change mid-flight and it just curves towards the new one.
 */
function moveFollowPoint(elapsed:Float)
{
    // big jumps (switching sides, forced positions) pick which way the arc bends, small ones (sing offsets) leave it alone
    var jumpX = camTargetX - lastTargetX;
    var jumpY = camTargetY - lastTargetY;
    if (jumpX * jumpX + jumpY * jumpY > arcMinJump * arcMinJump)
        arcSign = camTargetX >= followPoint.x ? -1 : 1; // bends upwards whichever way it travels
    lastTargetX = camTargetX;
    lastTargetY = camTargetY;

    // a "follow pos" tween drives the point directly so the ease curve isn't smoothed a second time, the sing offset is smoothed and added on top
    if (camPosTween != null)
    {
        var offsetStep = 1 - Math.exp(-elapsed * settings.followSpeed * cameraSpeed * playbackRate);

        tweenOffsetX += (singOffsetX - tweenOffsetX) * offsetStep;
        tweenOffsetY += (singOffsetY - tweenOffsetY) * offsetStep;

        followPoint.setPosition(camTweenPos.x + tweenOffsetX, camTweenPos.y + tweenOffsetY);
        return;
    }

    // before the song starts (level fading in, countdown) there's nothing to travel for: sit exactly on the target.
    // this also covers anything that moves between onCreatePost and the first frame (characters, zoom, the engine's own camera smoothing)
    if (startingSong)
    {
        followPoint.setPosition(camTargetX, camTargetY);
        FlxG.camera.snapToTarget();
        return;
    }

    var step = 1 - Math.exp(-elapsed * settings.followSpeed * cameraSpeed * playbackRate);

    var angle = arcSign * settings.arcAngle * Math.PI / 180;
    var c = Math.cos(angle);
    var s = Math.sin(angle);

    var errX = camTargetX - followPoint.x;
    var errY = camTargetY - followPoint.y;

    followPoint.x += (errX * c - errY * s) * step;
    followPoint.y += (errX * s + errY * c) * step;
}

/**
 * Keeps the game camera bigger than the screen.
 */
function applyViewport()
{
    var cam = FlxG.camera;
    var w = FlxG.width + expandGameBy;
    var h = FlxG.height + expandGameBy;
    var offset = -expandGameBy / 4;

    if (cam.width != w) cam.width = w;
    if (cam.height != h) cam.height = h;
    if (cam.x != offset) cam.x = offset;
    if (cam.y != offset) cam.y = offset;
}

// ------------------------------------------------------------------ helpers

function getAnim(char):String
{
    var anim = char.animation.curAnim;
    return anim != null ? anim.name : '';
}

/**
 * Which direction a character is singing: 0 left, 1 down, 2 up, 3 right, -1 if it isn't singing.
 */
function getSingDir(char):Int
{
    var anim = getAnim(char);
    if (anim.indexOf('singLEFT') == 0) return 0;
    if (anim.indexOf('singDOWN') == 0) return 1;
    if (anim.indexOf('singUP') == 0) return 2;
    if (anim.indexOf('singRIGHT') == 0) return 3;
    return -1;
}

function getCharList(side:String)
{
    var s = side == null ? '' : side.toLowerCase();
    if (s == 'bf' || s == 'boyfriend' || s == 'player') return bfChars;
    if (s == 'opponent' || s == 'dad') return opponentChars;

    trace('unknown camera side "' + side + '", use "bf" or "opponent"');
    return null;
}

function toNumber(value:String):Float
{
    return value == null ? Math.NaN : Std.parseFloat(value);
}

/**
 * Frame rate independent "move towards target", same maths as the lua `lerp(target, current, exp(-elapsed * rate))`.
 */
function decay(current:Float, target:Float, rate:Float, elapsed:Float):Float
{
    return target + (current - target) * Math.exp(-elapsed * rate);
}