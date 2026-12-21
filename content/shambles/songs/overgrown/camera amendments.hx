var settings = getVar("cameraSettings");

function onCreatePost()
{
    skipCountdown = true;
    
    dad.cameraPosition[0] = 100;
    dad.cameraPosition[1] = -250;
    getVar("melanie").cameraPosition[0] = 50;
    getVar("melanie").cameraPosition[1] = -220;
    boyfriend.cameraPosition[0] = 300;
    boyfriend.cameraPosition[1] = -280;

    settings = getVar("cameraSettings");

    settings.boyfriendOffsets = [25, 20];
    settings.opponentOffsets = [25, 20];
    settings.boyfriendZoomOffsets = [90, 230];
    settings.opponentZoomOffsets = [-600, 200];
    settings.smallestPossibleZoom = 0.7;
    settings.followSpeed = 20;
    //camHUD.alpha = 0;
}

function onBeatHit()
{
    switch(curBeat)
    {
        case  440:
            FlxG.camera.fade(FlxColor.BLACK, getTimeForBeats(4));
            FlxTween.tween(camHUD, {alpha: 0}, getTimeForBeats(4), {ease:FlxEase.quartOut});
    }
}

function getTimeForBeats(beats:Float)
{
    return (Conductor.crotchet / 1000) * beats / playbackRate;
}