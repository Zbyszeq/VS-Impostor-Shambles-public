package funkin.states;

import funkin.data.WeekData;
import funkin.objects.ui.UIButton;

import flixel.group.FlxSpriteGroup;
import flixel.group.FlxGroup.FlxTypedGroup;

import funkin.backend.Difficulty;

import flixel.addons.transition.FlxTransitionSprite.TransitionStatus;
import funkin.backend.BaseTransitionState;
import flixel.addons.transition.FlxTransitionableState;

class ServersState extends MusicBeatSubstate
{
    public var skipTransition:Bool = false;
    public var canDoAnythin:Bool = false;

    public static final FONT_COLOR:FlxColor = 0xFF7A5A80;

    var xbutton:UIButton;
    var joinGameButton:UIButton;

    var leftGrp:FlxSpriteGroup;
    var rightGrp:FlxSpriteGroup;
    var topGrp:FlxSpriteGroup;

    var weekLabelGrp:FlxTypedGroup<WeekLabel>;

    private static var curWeek:Int = 0;
    var loadedWeeks:Array<WeekData> = [];

    var sidebarLeft:FlxSprite;

    var weekNameText:FlxText;
    var weekDescriptionText:FlxText;
    var songListText:FlxText;

    public function new(?instant:Bool = false)
    {
        super();
        skipTransition = instant;
    }

    override function create()
    {
        super.create();

        PlayState.isStoryMode = true;
		WeekData.reloadWeekFiles(true);

        DiscordClient.changePresence("Browsing the servers", null);

        if(curWeek >= WeekData.weeksList.length) curWeek = 0;

        leftGrp = new FlxSpriteGroup();
        rightGrp = new FlxSpriteGroup();
        topGrp = new FlxSpriteGroup();
        topGrp.cameras = [MainMenuState.instance.camOther];

        weekLabelGrp = new FlxTypedGroup<WeekLabel>();


        xbutton = new UIButton(0, 0, 80, 80, "ui/buttons/defaultUIbutton", ICON_ONLY);
		xbutton.setItemsAlignment(CENTER);
        xbutton.scrollFactor.set();
		xbutton.setIcon("x");
		xbutton.scaleElements(0.2);
        topGrp.add(xbutton);

        var serverslabel:UIButton = new UIButton(100, 0, 300, 80, "ui/buttons/defaultUIbutton", TEXT_ONLY); //not really a usable button but oh well it works too
        serverslabel.setItemsAlignment(CENTER);
        serverslabel.scrollFactor.set();
		serverslabel.setAttachedText("servers", 50);
		serverslabel.setAttachedTextColor(0xFFFF98B0);
		serverslabel.scaleElements(0.2);
        topGrp.add(serverslabel);

        sidebarLeft = new FlxSprite().loadGraphic(Paths.image("ui/menus/servers/sidebar_left"));
        sidebarLeft.antialiasing = ClientPrefs.globalAntialiasing;
        sidebarLeft.screenCenter(Y);
        sidebarLeft.y += 5;
        sidebarLeft.offset.x = 2; //the left side is antialiased in the image, this just gets rid of a weird gap
        leftGrp.add(sidebarLeft);

        var sidebarRight:FlxSprite = new FlxSprite().loadGraphic(Paths.image("ui/menus/servers/sidebar_right"));
        sidebarRight.antialiasing = ClientPrefs.globalAntialiasing;
        sidebarRight.screenCenter(Y);
        sidebarRight.x = FlxG.width - sidebarRight.width;
        sidebarRight.offset.x = -2; //same here
        sidebarRight.scale.y = 1.01; //stretch it out juuust a little
        rightGrp.add(sidebarRight);

        add(topGrp);
        add(leftGrp);
        add(rightGrp);
        add(weekLabelGrp);

        var separatorThingy:FlxSprite = new FlxSprite(5, sidebarLeft.y + 100).makeGraphic(325, 5, FONT_COLOR);
        separatorThingy.antialiasing = ClientPrefs.globalAntialiasing;
        leftGrp.add(separatorThingy);

        weekNameText = new FlxText(5,sidebarLeft.y + 40,325, "");
        weekNameText.setFormat(Paths.font("vcr.ttf"), 55, FONT_COLOR, CENTER);
        weekNameText.antialiasing = ClientPrefs.globalAntialiasing;
        leftGrp.add(weekNameText);

        weekDescriptionText = new FlxText(5,separatorThingy.y + 15,325, "");
        weekDescriptionText.setFormat(Paths.font("vcr.ttf"), 18, FONT_COLOR, CENTER);
        weekDescriptionText.antialiasing = ClientPrefs.globalAntialiasing;
        leftGrp.add(weekDescriptionText);
        
        var songsLabelText:FlxText = new FlxText(5, weekDescriptionText.y + 190, 0, "SONGS:");
        songsLabelText.setFormat(Paths.font("vcr.ttf"), 30, FONT_COLOR, LEFT);
        songsLabelText.antialiasing = ClientPrefs.globalAntialiasing;
        leftGrp.add(songsLabelText);

        songListText = new FlxText(5, songsLabelText.y + 35, 325, "- Song 1\n- Song 2\n- Song 3\n- Song 4");
        songListText.setFormat(Paths.font("vcr.ttf"), 20, FONT_COLOR, LEFT);
        songListText.antialiasing = ClientPrefs.globalAntialiasing;
        leftGrp.add(songListText);

        joinGameButton = new UIButton(30, sidebarLeft.y + sidebarLeft.height - 100, 270, 60, "ui/buttons/defaultUIbutton", TEXT_ONLY);
        joinGameButton.setItemsAlignment(CENTER);
        joinGameButton.scrollFactor.set();
		joinGameButton.setAttachedText("join game", 37);
		joinGameButton.setAttachedTextColor(0xFFFF98B0);
		joinGameButton.scaleElements(0.2);
        leftGrp.add(joinGameButton);

        fitTexts();


        for(i in 0...WeekData.weeksList.length)
        {
            var weekFile:WeekData = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
            loadedWeeks.push(weekFile);

            addWeekLabel(0, 50 + (i * 60), weekFile.rolesFlag, weekFile.iconUsed, weekFile.map, weekFile.songs.length, weekFile.crew);
        }

        if(!skipTransition)
        {
            topGrp.y -= 120;
            leftGrp.x -= 400;
            rightGrp.x += 700;
        }
        else
        {
            if (!FlxTransitionableState.skipNextTransOut && MusicBeatState.transitionOutState != NONE)
            {
                openSubState(Type.createInstance(BaseTransitionState.getTransitionFromState(MusicBeatState.transitionOutState), [TransitionStatus.OUT]));
            }
        }

        new FlxTimer().start(0.5, function(tmr:FlxTimer)
        {
            if(skipTransition)
            {
                canDoAnythin = true;
            }
            else
            {
                startOpenAnim();
                new FlxTimer().start(0.5, function(tmr:FlxTimer)
                {
                    canDoAnythin = true;
                }, 1);
            }
        }, 1);

        cameras = [MainMenuState.instance.camSubstate];
        updateLeftSidebarInfo();
    }

    function resetTexts()
    {
        weekNameText.x = sidebarLeft.x + 5;
        weekNameText.scale.x = 1;
        weekNameText.fieldWidth = 325;
        weekDescriptionText.x = sidebarLeft.x + 5;
        weekDescriptionText.scale.x = 1;
        weekDescriptionText.fieldWidth = 325;
    }

    function updateLeftSidebarInfo()
    {
        var selectedWeekData:WeekData = loadedWeeks[curWeek];
        weekNameText.text = selectedWeekData.weekName.toUpperCase();
        weekDescriptionText.text = selectedWeekData.weekDescription;
        songListText.text = "";
        for(num => songData in selectedWeekData.songs)
        {
            // [0] = songId, [1] = icon, [2] = display name
            var displayName:String = (songData.length > 2 && songData[2] != null && songData[2] != "") ? songData[2] : songData[0];
            songListText.text += "- " + displayName;
            if(num != selectedWeekData.songs.length)
                songListText.text += "\n";
        }
        resetTexts();
        fitTexts();
    }

    function fitTexts()
    {
        var factor:Float = 1.05;
        while(weekNameText.height > 60)
        {
            weekNameText.scale.x /= factor;
            weekNameText.fieldWidth *= factor;
            weekNameText.x -= weekNameText.fieldWidth * (factor - 1) / (2 * factor);
        }
        while(weekDescriptionText.height > 215)
        {
            weekDescriptionText.scale.x /= factor;
            weekDescriptionText.fieldWidth *= factor;
            weekDescriptionText.x -= weekDescriptionText.fieldWidth * (factor - 1) / (2 * factor);
        }
    }

    function addWeekLabel(x,y, rolesFlag:Bool, icon:String, map:String, songAmount:Int, crew:Int)
    {
        var weekLabel:WeekLabel = new WeekLabel(x,y, rolesFlag, icon, map, songAmount, crew);
        weekLabelGrp.add(weekLabel);
    }

    function changeSelection(x:Int, ?set:Bool = false)
    {
        FlxG.mouse.visible = false;
        curWeek += x;
        if(set) curWeek = x;
        if(curWeek < 0) curWeek = WeekData.weeksList.length - 1;
        if(curWeek >= WeekData.weeksList.length) curWeek = 0;
        if(WeekData.weeksList.length > 1) FlxG.sound.play(Paths.sound('scrollMenu'));
        updateLeftSidebarInfo();
    }

    override function update(elapsed:Float)
    {
        super.update(elapsed);

        weekLabelGrp.forEach(function(weekLabel:WeekLabel)
        {
            weekLabel.x = rightGrp.members[0].x + 50; //make sure the week labels are always attached to the right sidebar
            weekLabel.setSelected(false);
        });
        weekLabelGrp.members[curWeek].setSelected(true);

        if(canDoAnythin)
        {
            if(FlxG.mouse.overlaps(joinGameButton) && FlxG.mouse.visible)
            {
                if(joinGameButton.assetPath == "ui/buttons/defaultUIbutton")
                    FlxG.sound.play(Paths.sound("scrollMenu"));
                joinGameButton.changePath("ui/buttons/defaultUIbuttonSelected");
                joinGameButton.setAttachedTextColor(0xFFFFDBC7);
            }
            else
            {
                joinGameButton.changePath("ui/buttons/defaultUIbutton");
                joinGameButton.setAttachedTextColor(0xFFFF98B0);
            }
            if(FlxG.mouse.overlaps(xbutton) && FlxG.mouse.visible)
            {
                if(xbutton.assetPath == "ui/buttons/defaultUIbutton")
                    FlxG.sound.play(Paths.sound("scrollMenu"));
                xbutton.changePath("ui/buttons/defaultUIbuttonSelected");
            }
            else
            {
                xbutton.changePath("ui/buttons/defaultUIbutton");
            }
            if((FlxG.mouse.overlaps(xbutton) && FlxG.mouse.justPressed && FlxG.mouse.visible) || controls.BACK)
            {
                FlxG.sound.play(Paths.sound("cancelMenu"));
                closeAnim();
            }
            if((FlxG.mouse.overlaps(joinGameButton) && FlxG.mouse.justPressed && FlxG.mouse.visible) || controls.ACCEPT)
            {
                FlxG.sound.play(Paths.sound("confirmMenu"));
                canDoAnythin = false;
                FlxG.mouse.visible = false;
                selectWeek();
            }
            if(controls.UI_DOWN_P)
            {
                changeSelection(1);
            }

            if(controls.UI_UP_P)
            {
                changeSelection(-1);
            }
            for(num => label in weekLabelGrp.members)
            {
                if(FlxG.mouse.overlaps(label) && FlxG.mouse.visible)
                {
                    if(curWeek != num)
                    {
                        curWeek = num;
                        FlxG.sound.play(Paths.sound('scrollMenu'));
                        updateLeftSidebarInfo();
                    }
                }
            }
        }
    }

    function selectWeek()
	{
		// We can't use Dynamic Array .copy() because that crashes HTML5, here's a workaround.
        var songArray:Array<String> = [];
        var leWeek:Array<Dynamic> = loadedWeeks[curWeek].songs;
        for (i in 0...leWeek.length)
        {
            var songEntry:Array<Dynamic> = leWeek[i];
            if (songEntry.length > 0 && songEntry[0] != null && songEntry[0] != "")
                songArray.push(songEntry[0]);
        }

        if (songArray.length == 0)
        {
            Logger.log('Failed to load week. None of its songs have a songId.');
            canDoAnythin = true;
            return;
        }
        
        var diffic = Difficulty.getDifficultyFilePath(1);
        if (diffic == null) diffic = '';
        
        var ret = PlayState.prepareForWeek(songArray, 1, true);
        
        if (ret != null)
        {
            Logger.log('Failed to load week. \nException: $ret');
            canDoAnythin = true;
            return;
        }
        
        PlayState.storyMeta.score = 0;
        PlayState.storyMeta.misses = 0;
        if (FlxG.sound.music != null)
        {
            FlxG.sound.music.onComplete = null;
            FlxG.sound.music.stop();
        }
        
        FlxG.switchState(PlayState.new);
        FreeplayState.destroyFreeplayVocals();
	}

    override function close()
    {
        MainMenuState.instance.tweenButtonsIn();
        MainMenuState.instance.tweenLogoIn();
        MainMenuState.instance.canDoAnythin = false;
        new FlxTimer().start(0.4, function(tmr:FlxTimer)
        {
            MainMenuState.instance.canDoAnythin = true;
        }, 1);
        super.close();
    }

    function startOpenAnim()
    {
        FlxTween.tween(topGrp, {y: topGrp.y + 120}, 0.4, {ease: FlxEase.backOut});
        FlxTween.tween(leftGrp, {x: leftGrp.x + 400}, 0.4, {ease: FlxEase.cubeOut});
        FlxTween.tween(rightGrp, {x: rightGrp.x - 700}, 0.4, {ease: FlxEase.cubeIn});
    }

    function closeAnim()
    {
        canDoAnythin = false;
        FlxTween.tween(topGrp, {y: topGrp.y - 120}, 0.4, {ease: FlxEase.backIn});
        FlxTween.tween(leftGrp, {x: leftGrp.x - 400}, 0.4, {ease: FlxEase.cubeIn});
        FlxTween.tween(rightGrp, {x: rightGrp.x + 700}, 0.4, {ease: FlxEase.cubeIn});
        new FlxTimer().start(0.4, function(tmr:FlxTimer)
        {
            close();
        }, 1);
    }
}

class WeekLabel extends FlxSpriteGroup
{
    var label:FlxSprite;
    public var isSelected:Bool = false;

    public function new(x,y, rolesFlag:Bool, icon:String, map:String, songAmount:Int, crew:Int)
    {
        super(x,y);
        if(crew > 10) crew = 10;

        label = new FlxSprite(x,y).loadGraphic(Paths.image("ui/menus/servers/leButton"));
        label.antialiasing = ClientPrefs.globalAntialiasing;
        var roleSuffix = rolesFlag ? "on" : "off";
        var rolesLabel:FlxSprite = new FlxSprite(x + 183, y + 65).loadGraphic(Paths.image("ui/menus/servers/roles_" + roleSuffix));
        rolesLabel.antialiasing = ClientPrefs.globalAntialiasing;
        var labelIcon:FlxSprite = new FlxSprite(x, y - 10).loadGraphic(Paths.image("ui/menus/servers/icons/" + icon));
        labelIcon.antialiasing = ClientPrefs.globalAntialiasing;
        labelIcon.setGraphicSize(-1, label.height + 5); //width is -1 here so it keeps the aspect ratio, we want the height to be fit
        labelIcon.updateHitbox();
        var crewText:FlxText = new FlxText(x + label.width - 120, y + 18, 110, crew + "/10");
        crewText.setFormat(Paths.font("codename.ttf"), 45, ServersState.FONT_COLOR, RIGHT);
        crewText.antialiasing = ClientPrefs.globalAntialiasing;
        var crewIcon:FlxSprite = new FlxSprite(x, y + 15).loadGraphic(Paths.image("ui/menus/servers/icons/crew"));
        crewIcon.antialiasing = ClientPrefs.globalAntialiasing;
        crewIcon.setGraphicSize(-1, label.height - 45);
        crewIcon.updateHitbox();
        crewIcon.x = crewText.x - crewIcon.width - 5;
        var plural = songAmount > 1 ? "s" : "";
        var infoText:FlxText = new FlxText(labelIcon.x + labelIcon.width + 5, y + 14, crewIcon.x - 5 -(labelIcon.x + labelIcon.width + 5), map.toUpperCase() + " | " + songAmount + " song" + plural);
        infoText.setFormat(Paths.font("codename.ttf"), 35, ServersState.FONT_COLOR, CENTER);
        infoText.antialiasing = ClientPrefs.globalAntialiasing;
        add(label);
        add(rolesLabel);
        add(labelIcon);
        add(crewText);
        add(crewIcon);
        add(infoText);
    }

    public function setSelected(shouldBeSelected:Bool)
    {
        if(this.isSelected != shouldBeSelected)
        {
            var suffix = shouldBeSelected ? "_selected" : "";
            label.loadGraphic(Paths.image("ui/menus/servers/leButton" + suffix));
            label.offset.x = shouldBeSelected ? 4 : 0;
            label.offset.y = shouldBeSelected ? 4 : 0;
        }
        this.isSelected = shouldBeSelected;
    }
}