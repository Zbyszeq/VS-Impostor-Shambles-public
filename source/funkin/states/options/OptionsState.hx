package funkin.states.options;

import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.FlxG;
import flixel.FlxSprite;

import funkin.data.*;
import funkin.states.*;
import funkin.objects.*;

import funkin.states.extrastuff.BGStars;

class OptionsState extends MusicBeatState
{
	public static var onPlayState:Bool = false;
	
	var options:Array<String> = [
		'Notes',
		'Controls',
		'Adjust Delay and Combo',
		'Graphics',
		'Visuals and UI',
		'Gameplay',
		"Misc"
	];
	private var grpOptions:FlxTypedGroup<Alphabet>;
	
	private static var curSelected:Int = 0;
	public static var menuBG:FlxSprite;
	
	var justLeftSubState = false;
	
	public function openSelectedSubstate(label:String)
	{
		switch (label)
		{
			case 'Notes':
				openSubState(new funkin.states.options.NoteSettingsSubState());
			case 'Controls':
				openSubState(new funkin.states.options.ControlsSubState());
			case 'Graphics':
				openSubState(new funkin.states.options.GraphicsSettingsSubState());
			case 'Visuals and UI':
				openSubState(new funkin.states.options.VisualsUISubState());
			case 'Gameplay':
				openSubState(new funkin.states.options.GameplaySettingsSubState());
			case 'Misc':
				openSubState(new funkin.states.options.MiscSubState());
			case 'Mods':
				openSubState(new funkin.states.options.ModOptionsSubState());
			case 'Adjust Delay and Combo':
				FlxG.switchState(funkin.states.options.NoteOffsetState.new);
		}
	}
	
	var selectorLeft:Alphabet;
	var selectorRight:Alphabet;
	
	override function create()
	{
		DiscordClient.changePresence("Options Menu");

		persistentUpdate = persistentDraw = true;
		
		// if(funkin.data.ModOptions.options.)
		
		initStateScript();
		
		var purpleBG:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF0C0813);
		purpleBG.screenCenter();
		add(purpleBG);

		add(BGStars.get().dir(UP));
		
		grpOptions = new FlxTypedGroup<Alphabet>();
		add(grpOptions);
		
		if (funkin.data.ModOptions.list.length > 0) options.insert(options.indexOf('Misc'), 'Mods');
		
		for (i in 0...options.length)
		{
			var optionText:Alphabet = new Alphabet(0, 0, options[i], true);
			optionText.screenCenter();
			optionText.y += (100 * (i - (options.length / 2))) + 50;
			grpOptions.add(optionText);
			optionText.setLetterColorTransform(0,0,0,1,255,255,255,0);
		}
		
		selectorLeft = new Alphabet(0, 0, '>', true);
		add(selectorLeft);
		selectorRight = new Alphabet(0, 0, '<', true);
		add(selectorRight);
		selectorLeft.setLetterColorTransform(0,0,0,1,255,255,255,0);
		selectorRight.setLetterColorTransform(0,0,0,1,255,255,255,0);
		
		changeSelection();
		
		super.create();
		
		scriptGroup.call('onCreate', []);
	}
	
	override function closeSubState()
	{
		ClientPrefs.flush();
		
		super.closeSubState();

		insert(1, BGStars.get().dir(UP));//listen here you little shit if you remove my fucking stars I'm adding them back with force
		//fuck you flixel
		justLeftSubState = true;
	}
	
	override function update(elapsed:Float)
	{
		super.update(elapsed);
		
		if(subState == null)
		{
			if (controls.UI_UP_P)
			{
				changeSelection(-1);
			}
			if (controls.UI_DOWN_P)
			{
				changeSelection(1);
			}
			
			if (controls.BACK && !justLeftSubState)
			{
				FlxG.sound.play(Paths.sound('cancelMenu'));
				if (onPlayState)
				{
					FlxG.switchState(PlayState.new);
					FlxG.sound.music.volume = 0;
				}
				else FlxG.switchState(MainMenuState.new);
			}
			
			if (controls.ACCEPT)
			{
				openSelectedSubstate(options[curSelected]);
			}
		}
		
		scriptGroup.call('onUpdatePost', [elapsed]);
		justLeftSubState = false;
	}
	
	function changeSelection(diff:Int = 0)
	{
		curSelected = FlxMath.wrap(curSelected + diff, 0, options.length - 1);
		
		if (scriptGroup.call('onChangeSelection', [curSelected]) == ScriptConstants.STOP_FUNC) return;
		
		for (idx => item in grpOptions.members)
		{
			item.targetY = idx - curSelected;
			
			item.alpha = 0.6;
			if (item.targetY == 0)
			{
				item.alpha = 1;
				selectorLeft.x = item.x - 63;
				selectorLeft.y = item.y;
				selectorRight.x = item.x + item.width + 15;
				selectorRight.y = item.y;
			}
		}
		FlxG.sound.play(Paths.sound('scrollMenu'));
	}
}
