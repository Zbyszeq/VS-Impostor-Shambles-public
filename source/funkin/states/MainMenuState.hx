package funkin.states;

import funkin.backend.macro.GitMacro;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.input.keyboard.FlxKey;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

import funkin.data.*;
import funkin.states.options.*;
import funkin.states.*;
import funkin.states.editors.MasterEditorMenu;

import funkin.objects.ui.UIButton;
import funkin.states.extrastuff.BGStars;
import funkin.states.extrastuff.BGBeans;

import funkin.game.shaders.AdjustColorShader;

// todo add null safety later
class MainMenuState extends MusicBeatState
{
	public static var curSelected:Int = 0;
	
	final debugKeys:Array<FlxKey> = ClientPrefs.copyKey(ClientPrefs.keyBinds.get('debug_1'));

	public static var instance:MainMenuState;
    public static var logoscale:Float = -1;

	public var selectedSomethin:Bool = false;
    public var canDoAnythin:Bool = false;
    var timeNotMoving:Float = 0;

    var buttonsGrp:FlxTypedGroup<UIButton>;

    var logo:FlxSprite;
    var wackyText:FlxText;

	var barTop:FlxSprite;
    var barBottom:FlxSprite;

    var servers:UIButton;
    var freeplay:UIButton;
    var extras:UIButton;
    var options:UIButton;
    var credits:UIButton;
    var wiki:UIButton;

    public var camSubstate:FlxCamera;
    var camBars:FlxCamera;
    public var camOther:FlxCamera;

    var desiredlogoscale:Float = 0.5;

    public static var queuedSubstate = null;
    public static var skipTransition:Bool = true;

    var disabledChoices:Array<Int> = [1,2,5];

	var desatShader:AdjustColor = new AdjustColor();
	
	override function create()
	{
		if(queuedSubstate != null)
			skipTransition = true;
		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		#end
		
		DiscordClient.changePresence("In the Menus");
		DiscordClient.changeLargeImage('icon');
		
		FlxG.cameras.reset();

        instance = this;
        canDoAnythin = false;
		
		persistentUpdate = persistentDraw = true;
		
		initStateScript();

		desatShader.saturation = -75;
		
		var purpleBG:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF0C0813);
		purpleBG.screenCenter();
		add(purpleBG);

        camSubstate = new FlxCamera();
        camBars = new FlxCamera();
        camOther = new FlxCamera();
        camSubstate.bgColor.alpha = 0;
        camBars.bgColor.alpha = 0;
        camOther.bgColor.alpha = 0;

        FlxG.cameras.add(camSubstate, false);
		FlxG.cameras.add(camBars, false);
		FlxG.cameras.add(camOther, false);

        add(BGStars.get().dir(LEFT));

        BGBeans.readJSONBeans();

        add(BGBeans.get());

        var shit_glow:FlxSprite = new FlxSprite().loadGraphic(Paths.image("ui/menus/glow"));
		shit_glow.setGraphicSize(FlxG.width, FlxG.height);
		shit_glow.updateHitbox();
		shit_glow.screenCenter();
		shit_glow.antialiasing = ClientPrefs.globalAntialiasing;
		shit_glow.alpha = 1;
		shit_glow.blend = ADD;
		add(shit_glow);

        barBottom = new FlxSprite().loadGraphic(Paths.image("ui/menus/bar2"));
        barBottom.antialiasing = ClientPrefs.globalAntialiasing;
        barBottom.cameras = [camBars];
		barBottom.scale.set(0.27, 0.27);
		barBottom.updateHitbox();
        barBottom.y = FlxG.height - barBottom.height;

        barTop = new FlxSprite().loadGraphic(Paths.image("ui/menus/bar"));
        barTop.antialiasing = ClientPrefs.globalAntialiasing;
        barTop.cameras = [camBars];
		barTop.scale.set(0.27, 0.27);
		barTop.updateHitbox();
		barTop.y = 0;

        buttonsGrp = new FlxTypedGroup<UIButton>();

        servers = new UIButton(20, 90, 333, 86, "ui/buttons/defaultUIbutton");
		servers.setItemsAlignment(TEXT_ON_RIGHT);
        servers.scrollFactor.set();
		servers.setAttachedText("servers", 50);
		servers.setAttachedTextColor(0xFFFF98B0);
		servers.setIcon("signal");
		servers.scaleElements(0.2);
		buttonsGrp.add(servers);

        freeplay = new UIButton(20, 190, 333, 86, "ui/buttons/defaultUIbutton");
		freeplay.setItemsAlignment(TEXT_ON_RIGHT);
        freeplay.scrollFactor.set();
		freeplay.setAttachedText("freeplay", 50);
		freeplay.setAttachedTextColor(0xFFFF98B0);
		freeplay.setIcon("mic");
		freeplay.scaleElements(0.2);
		buttonsGrp.add(freeplay);

        if(FlxG.random.int(1,1000000) == 1)
        {
            freeplay.resize(1500, 86);
            freeplay.setAttachedText("freeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee", 50);
        }

        extras = new UIButton(20, 290, 333, 86, "ui/buttons/defaultUIbutton");
		extras.setItemsAlignment(TEXT_ON_RIGHT);
        extras.scrollFactor.set();
		extras.setAttachedText("extras", 50);
		extras.setAttachedTextColor(0xFFFF98B0);
		extras.setIcon("cone");
		extras.scaleElements(0.2);
		buttonsGrp.add(extras);

        options = new UIButton(20, 390, 333, 86, "ui/buttons/defaultUIbutton");
		options.setItemsAlignment(TEXT_ON_RIGHT);
        options.scrollFactor.set();
		options.setAttachedText("options", 50);
		options.setAttachedTextColor(0xFFFF98B0);
		options.setIcon("cog");
		options.scaleElements(0.2);
		buttonsGrp.add(options);

        credits = new UIButton(20, 490, 177, 146, "ui/buttons/defaultUIbutton");
		credits.setItemsAlignment(TEXT_ABOVE);
        credits.scrollFactor.set();
		credits.setAttachedText("credits", 50);
		credits.setAttachedTextColor(0xFFFF98B0);
		credits.setIcon("card");
		credits.scaleElements(0.2);
		buttonsGrp.add(credits);

        wiki = new UIButton(207, 490, 145, 146, "ui/buttons/defaultUIbutton");
		wiki.setItemsAlignment(TEXT_ABOVE);
        wiki.scrollFactor.set();
		wiki.setAttachedText("wiki", 50);
		wiki.setAttachedTextColor(0xFFFF98B0);
		wiki.setIcon("panel");
		wiki.scaleElements(0.2);
		buttonsGrp.add(wiki);


		for (num => memb in buttonsGrp)
        {
            if(disabledChoices.contains(num))
                for(subMember in memb.members)
					subMember.shader = desatShader.shader;
        }

        logo = new FlxSprite(FlxG.width / 2 - 230, -25).loadGraphic(Paths.image("ui/logo"));
        logo.scrollFactor.set();
        if(TitleState.logoscale != -1)
            logo.scale.set(TitleState.logoscale, TitleState.logoscale);
        
        logo.antialiasing = ClientPrefs.globalAntialiasing;
        logo.cameras = [camOther];

        wackyText= new FlxText(0, 7, 0, "FRIDAY NIGHT FUNKIN' - VS IMPOSTOR");
        wackyText.setFormat(Paths.font("codename.ttf"), 30, FlxColor.WHITE, LEFT);
        wackyText.scale.set(0.75,0.75);
        wackyText.antialiasing = ClientPrefs.globalAntialiasing;
        wackyText.cameras = [camOther];

        if(TitleState.titleEasterEgg)
            wackyText.text = "FRIDAY NIGHT FUNKIN' - VS IMPTOTOR";

        add(buttonsGrp);

        add(barTop);
        add(barBottom);

        add(wackyText);
        add(logo);

        if(!skipTransition)
        {
            for (memb in buttonsGrp)
            {
                memb.x -= 400;
            }
            barTop.y = -barTop.height;
            barBottom.y = FlxG.height;

            tweenButtonsIn();
            logo.screenCenter();
            logo.y -= 30;
            wackyText.y = TitleState.titleY;
            wackyText.scale.set(1,1);
            FlxTween.tween(wackyText, {y: 7}, 0.4, {ease: FlxEase.sineInOut});
            FlxTween.tween(wackyText.scale, {x: 0.75, y: 0.75}, 0.4, {ease: FlxEase.sineInOut});
            FlxTween.tween(logo, {x: FlxG.width / 2 - 230, y:-25}, 0.4, {ease: FlxEase.sineInOut});
            FlxTween.tween(barTop, {y: 0}, 0.3, {ease: FlxEase.quadOut});
            FlxTween.tween(barBottom, {y: FlxG.height - barBottom.height}, 0.3, {ease: FlxEase.quadOut});
        }
		skipTransition = true;


        new FlxTimer().start(0.4, function(tmr:FlxTimer)
        {
            canDoAnythin = true;
        }, 1);
		
		changeSelection();
		
		super.create();
		Conductor.bpm = 45;
		if(queuedSubstate != null)
        {
            for (memb in buttonsGrp)
            {
                memb.x -= 400;
            }
            logo.alpha = 0;
            wackyText.alpha = 0;
            openSubState(queuedSubstate);
			queuedSubstate = null;
        }
		scriptGroup.call('onCreate', []);
	}

	
	override function update(elapsed:Float)
	{
		final oldStep:Int = curStep;

		if(wackyText != null && logo != null)
            wackyText.x = logo.x + (logo.width - wackyText.width) / 2;

        if (FlxG.sound.music != null)
			Conductor.songPosition = FlxG.sound.music.time;

        logoscale = FlxMath.lerp(desiredlogoscale, logo.scale.x, Math.exp(-elapsed * 5));
        logo.scale.set(logoscale, logoscale);

		if ((FlxG.mouse.deltaScreenX != 0 && FlxG.mouse.deltaScreenY != 0) || FlxG.mouse.justPressed)
		{
			FlxG.mouse.visible = true;
			timeNotMoving = 0;
		}
		else
		{
			timeNotMoving += elapsed;
			if(timeNotMoving > 2) FlxG.mouse.visible = false;
		}

		if(!selectedSomethin && subState == null)
		{
			for(num => button in buttonsGrp.members)
			{
				if(FlxG.mouse.overlaps(button) && FlxG.mouse.visible)
				{
					if(curSelected != num)
					{
						curSelected = num;
						FlxG.sound.play(Paths.sound('scrollMenu'));
					}
				}
				
				button.changePath("ui/buttons/defaultUIbutton");
				button.setAttachedTextColor(0xFFFF98B0);
			}
			
			buttonsGrp.members[curSelected].changePath("ui/buttons/defaultUIbuttonSelected");
			buttonsGrp.members[curSelected].setAttachedTextColor(0xFFFFDBC7);

			if(canDoAnythin)
			{
				if(controls.UI_DOWN_P)
				{
					if(curSelected <= 3)
						changeSelection(1);
					else
						changeSelection(0, true);
				}

				if(controls.UI_UP_P)
				{
					if(curSelected <= 3)
						changeSelection(-1);
					else
						changeSelection(3, true);
				}

				if(controls.UI_LEFT_P)
				{
					if(curSelected == 5)
						changeSelection(-1);
				}
				if(controls.UI_RIGHT_P)
				{
					if(curSelected == 4)
						changeSelection(1);
				}

				if (controls.BACK)
				{
					selectedSomethin = true;
					FlxG.mouse.visible = false;
					FlxG.sound.play(Paths.sound('cancelMenu'));
					closeDaThing();
				}

				if (FlxG.keys.justPressed.TAB)
				{
					FlxG.switchState(ModsState.new);
				}

				if (FlxG.keys.anyJustPressed(debugKeys))
				{
					FlxG.switchState(MasterEditorMenu.new);
				}

				scriptGroup.set('curSelected', curSelected);

				if(controls.ACCEPT || (FlxG.mouse.justPressed && FlxG.mouse.visible && FlxG.mouse.overlaps(buttonsGrp.members[curSelected])))
				{
					if (scriptGroup.call('onSelect', [curSelected]) != ScriptConstants.STOP_FUNC)
					{
						if(!disabledChoices.contains(curSelected))
						{
							FlxG.sound.play(Paths.sound('confirmMenu'));
							//selectedSomethin = true;
							FlxG.mouse.visible = false;
						}  
						else
						{
							FlxG.sound.play(Paths.sound('cancelMenu'));
							FlxG.camera.shake(0.002, 0.1);
						}
						

						if(!disabledChoices.contains(curSelected))
						{
							var selectedButton = buttonsGrp.members[curSelected];
							selectedButton.scaleElements(0.35);
							FlxTween.num(selectedButton.elementScale, 0.2,0.2, {ease: FlxEase.cubeOut}, btnSize.bind(selectedButton)); //makes the button POP

							if(curSelected != 5)//this is the wiki, it doesn't open a substate
							{
								tweenButtonsOut(curSelected);
								tweenLogoOut();
								new FlxTimer().start(0.1, function(tmr:FlxTimer)
								{
									
									FlxTween.tween(selectedButton, {x: selectedButton.x - 400}, 0.4, {ease: FlxEase.backIn});
								}, 1);
							}

							switch(curSelected)
							{
								case 0:
									//MusicBeatState.switchState(new StoryMenuState());
									openSubState(new ServersState());
								case 1:
									CoolUtil.switchState(FreeplayState.new);
								case 2:
									//noting YET
								case 3:
									//openSubState(new SussyOptions());
									CoolUtil.switchState(funkin.states.options.OptionsState.new);
									OptionsState.onPlayState = false;
								case 4:
									CoolUtil.switchState(CreditsState.new);
								case 5:
									CoolUtil.browserLoad("https://github.com/Zbyszeq/VS-Impostor-Shambles");
									buttonsGrp.members[curSelected].visible = true;
									selectedSomethin = false;
							}
						}
					}
				}
			}
		}
		
		super.update(elapsed);
		
		scriptGroup.call('onUpdatePost', [elapsed]);
	}
	
	function changeSelection(x:Int = 0, ?set:Bool = false)
	{
		if (scriptGroup.call('onChangeSelection', [curSelected]) == ScriptConstants.STOP_FUNC) return;
		
		FlxG.mouse.visible = false;
        curSelected += x;
        if(set) curSelected = x;
        if(curSelected < 0) curSelected = buttonsGrp.members.length - 1;
        if(curSelected >= buttonsGrp.members.length) curSelected = 0;
        FlxG.sound.play(Paths.sound('scrollMenu'));
	}

	function closeDaThing()
    {
        desiredlogoscale = TitleState.logoscale;
        tweenButtonsOut();
        FlxTween.tween(wackyText, {y: TitleState.titleY}, 0.3, {ease: FlxEase.sineInOut});
        FlxTween.tween(wackyText.scale, {x: 1, y: 1}, 0.3, {ease: FlxEase.sineInOut});
        FlxTween.tween(logo, {x: TitleState.logoPos[0], y:TitleState.logoPos[1]}, 0.3, {ease: FlxEase.sineInOut});
        FlxTween.tween(barTop, {y: -barTop.height}, 0.3, {ease: FlxEase.quadOut});
        FlxTween.tween(barBottom, {y: FlxG.height}, 0.3, {ease: FlxEase.quadOut});

        new FlxTimer().start(0.4, function(tmr:FlxTimer)
        {
            doClose();
        }, 1);
    }

    function doClose()
    {
        CoolUtil.setTransSkip(true, true);
        CoolUtil.switchState(TitleState.new);
    }

    override function beatHit()
    {
        super.beatHit();
        logo.scale.set(desiredlogoscale + 0.015, desiredlogoscale + 0.015);
    }

    public function tweenButtonsIn(exclude:Int = -1)
    {
        for (num => memb in buttonsGrp)
        {
            if(num != exclude)
                FlxTween.tween(memb, {x: memb.x + 400}, 0.4, {ease: FlxEase.backOut});
        }
    }

    public function tweenButtonsOut(exclude:Int = -1)
    {
        for (num => memb in buttonsGrp)
        {
            if(num != exclude)
                FlxTween.tween(memb, {x: memb.x - 400}, 0.4, {ease: FlxEase.backIn});
        }
    }

    public function tweenLogoIn()
    {
        FlxTween.tween(logo, {alpha: 1}, 0.4, {ease: FlxEase.cubeOut});
        FlxTween.tween(wackyText, {alpha: 1}, 0.4, {ease: FlxEase.cubeOut});
    }

    public function tweenLogoOut()
    {
        FlxTween.tween(logo, {alpha: 0}, 0.4, {ease: FlxEase.cubeOut});
        FlxTween.tween(wackyText, {alpha: 0}, 0.4, {ease: FlxEase.cubeOut});
    }

    function btnSize(btn:UIButton, v:Float)
	{
		btn.scaleElements(v);
	}
}
