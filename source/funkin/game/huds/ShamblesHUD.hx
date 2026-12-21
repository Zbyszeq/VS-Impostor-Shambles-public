package funkin.game.huds;

import funkin.game.shaders.RGBShader;
import flixel.math.FlxRect;
import funkin.objects.HealthIcon;
import flixel.text.FlxText;

import flixel.group.FlxGroup.FlxTypedGroup;

@:access(funkin.states.PlayState)
class ShamblesHUD extends BaseHUD
{
	var ICON_CASCADE_X:Float = 90;
	var ICON_CASCADE_Y:Float = -50;

	var rightIcons:FlxTypedGroup<HealthIcon> = new FlxTypedGroup();
	var leftIcons:FlxTypedGroup<HealthIcon> = new FlxTypedGroup();

	var barOpponent:FlxSprite;
	var barPlayer:FlxSprite;

	var barClipRect:FlxRect;

	var barShaders:Array<RGBShader> = [];

	var healthLerpValueThing:Float = 1;

	var characterBarColorMap:Map<String, Array<Null<FlxColor>>> = [
		// "charactername"(in lowercase) => [r channel, g channel, b channel] (in case the r channel is null here, color gets pulled from the character file)
		"shamblesbf" => [0xFF4571CF, 0xFFA6D9F8, 0xFF2646A0],
		"alora" => [0xFFDB506A, 0xFFFFBAB7, 0xFF62164A],
		"melanie" => [0xFF416CCF, 0xFFC2D9F8, 0xFF2F2463]
	];

	final DEFAULT_BAR_COLORS:Array<FlxColor> = [0xFFFFFFFF, 0xFF968AA8, 0xFF2A2332];
	final STAT_ICON_COLORS:Array<FlxColor> = [0xFF524861, 0xFF2A2332, 0xFF968AA8];
	final TIME_BAR_COLORS:Array<FlxColor> = [0xFF524861, 0xFF2A2332, 0xFF968AA8];
	final MISS_FLASH_COLORS:Array<FlxColor> = [0xFF7D2431, 0xFF3F1219, 0xFFCA5F6E];

	var singingOverride:Array<Null<Bool>> = [null, null];

	static inline var STAT_ICON_SCALE:Float = 0.6;
	static inline var STAT_POP_X:Float = 0.7;
	static inline var STAT_POP_Y:Float = 0.75;
	static inline var RANK_SCALE:Float = 0.42;

	static inline var BAR_SCALE:Float = 0.55;
	static inline var HUD_Y_OFFSET:Float = 5;

	static inline var STAT_GAP:Float = 10;
	static inline var STAT_SLIDE_SPEED:Float = 10;
	var statsLeftEdge:Float = 0;

	var timeBarBgSpr:FlxSprite;
	var timeBarSpr:FlxSprite;
	var songTitleSpr:FlxSprite;
	var timeBarClipRect:FlxRect;
	var timeBarShader:RGBShader;
	var timeBarBGShader:RGBShader;

	var scoreIcon:FlxSprite;
	var missIcon:FlxSprite;
	var accuracyIcon:FlxSprite;
	var statIconShader:RGBShader;
	var missIconShader:RGBShader;

	var scoreText:FlxText;
	var missText:FlxText;
	var accuracyText:FlxText;

	var rankSpr:FlxSprite;
	var currentRank:String = "a";

	var targetScore:Int = 0;
	var displayScore:Float = 0;
	var shownScore:Int = 0;
	var lastAccuracy:Int = 0;
	var missFlash:Float = 0;

	var ratingGraphic:FlxSprite;
	var comboText:FlxText;

	static inline var COMBO_GAP:Float = 2;
	static inline var RATING_SCALE:Float = 0.35;
	static inline var RATING_POP:Float = 1.12;

	var ratingNameMap:Map<String, String> = [
		"epic" => "shambleful",
		"sick" => "sussy",
		"good" => "sus",
		"bad" => "sham",
		"shit" => "scrambled"
	];

	var iconbf:HealthIcon;
	var iconopp:HealthIcon;
	
	override function init()
	{
		name = 'SHAMBLES';

		barOpponent = new FlxSprite().loadGraphic(Paths.image("ui/healthBar"));
		barOpponent.scale.set(BAR_SCALE, BAR_SCALE);
		barOpponent.updateHitbox();
		barOpponent.screenCenter();
		barOpponent.antialiasing = ClientPrefs.globalAntialiasing;
		barOpponent.flipY = ClientPrefs.downScroll;

		barPlayer = new FlxSprite().loadGraphic(Paths.image("ui/healthBar"));
		barPlayer.scale.set(BAR_SCALE, BAR_SCALE);
		barPlayer.updateHitbox();
		barPlayer.screenCenter();
		barPlayer.antialiasing = ClientPrefs.globalAntialiasing;
		barPlayer.flipY = ClientPrefs.downScroll;

		add(barPlayer);
		add(barOpponent);

		iconbf = new HealthIcon(parent.boyfriend.healthIcon, true);
		iconbf.y = FlxG.height * (!ClientPrefs.downScroll ? 0.89 : 0.11) - 75;
		iconbf.visible = !ClientPrefs.hideHud;
		iconbf.alphaMultipler = ClientPrefs.healthBarAlpha;
		rightIcons.add(iconbf);
		
		iconopp = new HealthIcon(parent.dad.healthIcon, false);
		iconopp.y = FlxG.height * (!ClientPrefs.downScroll ? 0.89 : 0.11) - 75;
		iconopp.visible = !ClientPrefs.hideHud;
		iconopp.alphaMultipler = ClientPrefs.healthBarAlpha;
		leftIcons.add(iconopp);

		add(leftIcons);
		add(rightIcons);

		var daBarY = FlxG.height - barPlayer.height - 10;
		if(ClientPrefs.downScroll)
			daBarY = 10;
		daBarY += ClientPrefs.downScroll ? -HUD_Y_OFFSET : HUD_Y_OFFSET;

		barPlayer.y = daBarY;
		barOpponent.y = daBarY;
		
		barShaders[0] = new RGBShader(DEFAULT_BAR_COLORS[0], DEFAULT_BAR_COLORS[1], DEFAULT_BAR_COLORS[2]);
		barShaders[1] = new RGBShader(DEFAULT_BAR_COLORS[0], DEFAULT_BAR_COLORS[1], DEFAULT_BAR_COLORS[2]);

		barOpponent.shader = barShaders[0].shader;
		barPlayer.shader = barShaders[1].shader;

		barClipRect = new FlxRect(0, 0, barOpponent.frameWidth / 2, barOpponent.frameHeight);
		barOpponent.clipRect = barClipRect;
		changeHealthBarColors();

		initTimeBar();
		initStats();

		ratingGraphic = new FlxSprite();
		ratingGraphic.antialiasing = ClientPrefs.globalAntialiasing;
		ratingGraphic.alpha = 0;
		add(ratingGraphic);

		comboText = new FlxText(0, 0, FlxG.width, "");
		comboText.setFormat(Paths.font("codename.ttf"), 25, STAT_ICON_COLORS[1], CENTER, OUTLINE, STAT_ICON_COLORS[2]);
		comboText.borderSize = 2;
		comboText.antialiasing = ClientPrefs.globalAntialiasing;
		comboText.alpha = 0;
		add(comboText);
	}

	public function overrideOpponentSinging(?state:Bool = null)
	{
		singingOverride[1] = state;
	}

	public function overridePlayerSinging(?state:Bool = null)
	{
		singingOverride[0] = state;
	}

	public function changeHealthBarColorsAutoDetect()
	{
		var dadname = parent.dad.curCharacter.toLowerCase();
		if(characterBarColorMap.exists(dadname))
		{
			if(characterBarColorMap.get(dadname)[0] == null)
				barShaders[0].r = parent.dad.healthColour;
			else
			{
				barShaders[0].r = characterBarColorMap.get(dadname)[0];
			}
			barShaders[0].g = characterBarColorMap.get(dadname)[1];
			barShaders[0].b = characterBarColorMap.get(dadname)[2];
		}
		else
		{
			barShaders[0].r = parent.dad.healthColour;
			barShaders[0].g = DEFAULT_BAR_COLORS[1];
			barShaders[0].b = DEFAULT_BAR_COLORS[2];
		}

		var bfname = parent.boyfriend.curCharacter.toLowerCase();
		if(characterBarColorMap.exists(bfname))
		{
			if(characterBarColorMap.get(bfname)[0] == null)
				barShaders[1].r = parent.boyfriend.healthColour;
			else
			{
				barShaders[1].r = characterBarColorMap.get(bfname)[0];
			}
			barShaders[1].g = characterBarColorMap.get(bfname)[1];
			barShaders[1].b = characterBarColorMap.get(bfname)[2];
		}
		else
		{
			barShaders[1].r = parent.boyfriend.healthColour;
			barShaders[1].g = DEFAULT_BAR_COLORS[1];
			barShaders[1].b = DEFAULT_BAR_COLORS[2];
		}
	}

	public function changeHealthBarColors(?left:Array<Int> = null, ?right:Array<Int> = null, ?borderleft:Array<Array<Int>> = null, ?borderright:Array<Array<Int>> = null)
	{
		changeHealthBarColorsAutoDetect();

		if(left != null)
		{
			barShaders[0].r = FlxColor.fromRGB(left[0], left[1], left[2]);
		}
		if(right != null)
		{
			barShaders[1].r = FlxColor.fromRGB(right[0], right[1], right[2]);
		}

		//borders

		if(borderleft != null)
		{
			barShaders[0].g = FlxColor.fromRGB(borderleft[0][0], borderleft[0][1], borderleft[0][2]);
			barShaders[0].b = FlxColor.fromRGB(borderleft[1][0], borderleft[1][1], borderleft[1][2]);
		}

		if(borderright != null)
		{
			barShaders[1].g = FlxColor.fromRGB(borderright[0][0], borderright[0][1], borderright[0][2]);
			barShaders[1].b = FlxColor.fromRGB(borderright[1][0], borderright[1][1], borderright[1][2]);
		}
	}

	public function changeTimeBarColor(color:FlxColor)
	{
		timeBarShader.r = color;
	}

	function updateBarClip()
	{
		var bar = barOpponent;
		var swagRect = bar.clipRect;
		if(swagRect == null) swagRect = new FlxRect(0, 0, bar.frameWidth, bar.frameHeight);

		var ratio = Math.abs(healthLerpValueThing - 2);

		swagRect.width = bar.frameWidth * ratio / 2;

		bar.clipRect = swagRect;
	}
	
	function initTimeBar()
	{
		timeBarBgSpr = makeTimeBarSprite("ui/timeBarBG");
		timeBarSpr = makeTimeBarSprite("ui/timeBar");

		songTitleSpr = new FlxSprite().loadGraphic(Paths.image("ui/songs/" + PlayState.SONG.song.toLowerCase()));
		songTitleSpr.scale.set(0.36, 0.36);
		songTitleSpr.antialiasing = ClientPrefs.globalAntialiasing;
		songTitleSpr.updateHitbox();
		songTitleSpr.screenCenter(X);
		songTitleSpr.x -= 9;
		songTitleSpr.y = ClientPrefs.downScroll ? timeBarBgSpr.y - songTitleSpr.height + 30 : timeBarBgSpr.height - 30;

		timeBarBGShader = new RGBShader(TIME_BAR_COLORS[0], TIME_BAR_COLORS[1], TIME_BAR_COLORS[2]);
		timeBarBgSpr.shader = timeBarBGShader.shader;

		timeBarShader = new RGBShader(TIME_BAR_COLORS[0], TIME_BAR_COLORS[1], TIME_BAR_COLORS[2]);
		timeBarSpr.shader = timeBarShader.shader;

		timeBarClipRect = new FlxRect(0, 0, 0, timeBarSpr.frameHeight);
		timeBarSpr.clipRect = timeBarClipRect;

		add(timeBarBgSpr);
		add(timeBarSpr);
		add(songTitleSpr);

		changeTimeBarColor(0xFFDB506A);
	}

	function makeTimeBarSprite(image:String):FlxSprite
	{
		final spr = new FlxSprite().loadGraphic(Paths.image(image));
		spr.scale.set(0.36, 0.36);
		spr.antialiasing = ClientPrefs.globalAntialiasing;
		spr.updateHitbox();
		spr.screenCenter(X);
		spr.flipY = ClientPrefs.downScroll;
		spr.x -= 9;
		spr.y = ClientPrefs.downScroll ? FlxG.height - spr.height +1: -1;
		return spr;
	}

	function initStats()
	{
		statIconShader = new RGBShader(STAT_ICON_COLORS[0], STAT_ICON_COLORS[1], STAT_ICON_COLORS[2]);
		missIconShader = new RGBShader(STAT_ICON_COLORS[0], STAT_ICON_COLORS[1], STAT_ICON_COLORS[2]);

		scoreIcon = makeStatIcon("ui/score", statIconShader, 785, 5, 15);
		missIcon = makeStatIcon("ui/misses", missIconShader, 945, 7, 14);
		accuracyIcon = makeStatIcon("ui/accuracy", statIconShader, 1065, 9, 16);

		scoreText = makeStatText(scoreIcon.x + 35, "0");
		missText = makeStatText(missIcon.x + 40, "0");
		accuracyText = makeStatText(accuracyIcon.x + 40, "0%");

		statsLeftEdge = scoreIcon.x;
		updateStatsLayout(0, true);

		rankSpr = new FlxSprite().loadGraphic(Paths.image("ui/ranks/" + currentRank));
		rankSpr.scale.set(0.2, 0.2);
		rankSpr.antialiasing = ClientPrefs.globalAntialiasing;
		rankSpr.updateHitbox();
		rankSpr.setPosition(1200, ClientPrefs.downScroll ? FlxG.height - rankSpr.height - 25 : 25);
		rankSpr.visible = false;

		add(scoreIcon);
		add(missIcon);
		add(accuracyIcon);

		add(scoreText);
		add(missText);
		add(accuracyText);

		add(rankSpr);
	}

	function makeStatIcon(image:String, rgb:RGBShader, x:Float, upY:Float, downGap:Float):FlxSprite
	{
		final icon = new FlxSprite().loadGraphic(Paths.image(image));
		icon.scale.set(STAT_ICON_SCALE, STAT_ICON_SCALE);
		icon.antialiasing = ClientPrefs.globalAntialiasing;
		icon.updateHitbox();
		icon.shader = rgb.shader;
		icon.setPosition(x, ClientPrefs.downScroll ? FlxG.height - icon.height - downGap : upY);
		return icon;
	}

	function makeStatText(x:Float, text:String):FlxText
	{
		final txt = new FlxText(x, ClientPrefs.downScroll ? FlxG.height - 57 : 4, 0, text);
		txt.setFormat(Paths.font("codename.ttf"), 25, STAT_ICON_COLORS[1], LEFT, OUTLINE, STAT_ICON_COLORS[2]);
		txt.borderSize = 2;
		return txt;
	}

	inline function statTextWidth(txt:FlxText):Float
	{
		return txt.textField.textWidth + 4;
	}

	function placeStat(icon:FlxSprite, txt:FlxText, textOffset:Float, leftEdge:Float, elapsed:Float, snap:Bool):Float
	{
		icon.x = snap ? leftEdge : MathUtil.decayLerp(icon.x, leftEdge, STAT_SLIDE_SPEED, elapsed);
		txt.x = icon.x + textOffset;
		return leftEdge + textOffset + statTextWidth(txt);
	}

	function updateStatsLayout(elapsed:Float, snap:Bool = false)
	{
		var right:Float = placeStat(scoreIcon, scoreText, 35, statsLeftEdge, elapsed, snap);
		right = placeStat(missIcon, missText, 40, right + STAT_GAP, elapsed, snap);
		placeStat(accuracyIcon, accuracyText, 40, right + STAT_GAP, elapsed, snap);
	}

	function updateTimeBarClip()
	{
		final length:Float = parent.audio.songLength;
		final ratio:Float = length > 0 ? FlxMath.bound(Conductor.songPosition / length, 0, 1) : 0.0;

		timeBarClipRect.width = timeBarSpr.frameWidth * ratio;
		timeBarSpr.clipRect = timeBarClipRect;
	}

	function updateStatsAnimation(elapsed:Float)
	{
		// score counts up towards the real value
		displayScore = MathUtil.decayLerp(displayScore, targetScore, 5, elapsed);
		if (Math.abs(targetScore - displayScore) < 0.5) displayScore = targetScore;

		final rounded:Int = Math.round(displayScore);
		if (rounded != shownScore)
		{
			shownScore = rounded;
			scoreText.text = formatNumber(shownScore);
		}

		decayScale(scoreIcon, STAT_ICON_SCALE, elapsed);
		decayScale(missIcon, STAT_ICON_SCALE, elapsed);
		decayScale(accuracyIcon, STAT_ICON_SCALE, elapsed);
		decayScale(rankSpr, RANK_SCALE, elapsed);

		rankSpr.angle = MathUtil.decayLerp(rankSpr.angle, 0, 9, elapsed);

		if (missFlash > 0)
		{
			missFlash = MathUtil.decayLerp(missFlash, 0, 9, elapsed);
			if (missFlash < 0.01) missFlash = 0;
			applyMissColor(missFlash);
		}

		updateStatsLayout(elapsed);
	}

	function formatNumber(n:Int):String {
		var s = Std.string(Math.abs(n));
		var out = new StringBuf();
		for (i in 0...s.length) {
			if (i > 0 && (s.length - i) % 3 == 0) out.add(",");
			out.add(s.charAt(i));
		}
		return (n < 0 ? "-" : "") + out.toString();
	}

	inline function decayScale(spr:FlxSprite, target:Float, elapsed:Float)
	{
		final s:Float = MathUtil.decayLerp(spr.scale.x, target, 9, elapsed);
		spr.scale.set(s, s);
	}

	function applyMissColor(t:Float)
	{
		missIconShader.r = FlxColor.interpolate(STAT_ICON_COLORS[0], MISS_FLASH_COLORS[0], t);
		missIconShader.g = FlxColor.interpolate(STAT_ICON_COLORS[1], MISS_FLASH_COLORS[1], t);
		missIconShader.b = FlxColor.interpolate(STAT_ICON_COLORS[2], MISS_FLASH_COLORS[2], t);
	}

	function getRank(accuracy:Int, misses:Int):String
	{
		if (accuracy >= 99 && misses == 0) return "p";
		if (accuracy >= 95 && misses == 0) return "s";
		if (accuracy >= 90 && misses <= 5) return "a";
		if (accuracy >= 80 && misses <= 15) return "b";
		if (accuracy >= 70 && misses <= 30) return "c";
		if (accuracy >= 60 && misses <= 50) return "f";
		return "z";
	}

	function updateRank(rank:String)
	{
		if (currentRank == rank) return;

		currentRank = rank;
		rankSpr.loadGraphic(Paths.image("ui/ranks/" + rank));
		rankSpr.scale.set(0.55, 0.55);
	}

	
	override function onUpdateScore(score:Int = 0, accuracy:Float = 0, misses:Int = 0, missed:Bool = false)
	{
		if (rankSpr == null) return; // in case it gets called before init()

		targetScore = score;

		final acc:Int = Math.round(accuracy);

		missText.text = Std.string(misses);
		accuracyText.text = acc + "%";

		if (acc != lastAccuracy && ClientPrefs.scoreZoom) accuracyIcon.scale.set(STAT_POP_X, STAT_POP_Y);
		lastAccuracy = acc;

		updateRank(getRank(acc, misses));


		if (missed && ClientPrefs.scoreZoom)
		{
			missIcon.scale.set(STAT_POP_X, STAT_POP_Y);
			missFlash = 1.5;
		}
	}

	var displayHealth:Float = 1;
	
	override function update(elapsed:Float)
	{
		super.update(elapsed);
		var lerpFactor = 1 - Math.exp(-elapsed * 8 * parent.playbackRate);
		displayHealth = FlxMath.lerp(displayHealth, parent.health, lerpFactor);
		healthLerpValueThing = displayHealth;

		updateBarClip();
		updateIconsPosition();
		updateIconsScale(elapsed);
		updateIconsAnimation();

		updateTimeBarClip();
		updateStatsAnimation(elapsed);

		var mult = FlxMath.lerp(BAR_SCALE, barPlayer.scale.x, Math.exp(-elapsed * 9));
		barPlayer.scale.set(mult, mult);

		barOpponent.scale.set(barPlayer.scale.x, barPlayer.scale.y);
	}

	public function updateIconsAnimation()
	{
		leftIcons.forEach(function(icon:HealthIcon){
			icon.updateIconAnim((2 - parent.health) / 2);
		});
		rightIcons.forEach(function(icon:HealthIcon){
			icon.updateIconAnim(parent.health / 2);
		});	
	}

	public function updateIconsScale(elapsed:Float)
	{
		leftIcons.forEach(function(icon:HealthIcon){
			final mult:Float = MathUtil.decayLerp(icon.scale.x, icon.baseScale, 9, elapsed);
			icon.scale.set(mult, mult);
			icon.updateHitbox();
		});
		rightIcons.forEach(function(icon:HealthIcon){
			final mult:Float = MathUtil.decayLerp(icon.scale.x, icon.baseScale, 9, elapsed);
			icon.scale.set(mult, mult);
			icon.updateHitbox();
		});	
	}

	function updateIconsPosition()
	{
		final downScroll:Bool = ClientPrefs.downScroll;
    
		final baseY:Float = FlxG.height * (!downScroll ? 0.89 : 0.11) - 75 + (downScroll ? -HUD_Y_OFFSET : HUD_Y_OFFSET);
		final cascadeY:Float = downScroll ? -ICON_CASCADE_Y : ICON_CASCADE_Y;
		
		final lastLeft:Int = leftIcons.members.length - 1;
		final together:Float = lastLeft > 0 ? Math.min(leftIcons.members[0].baseScale, leftIcons.members[lastLeft].baseScale) : 0;
		for (i in 0...leftIcons.members.length)
		{
			final icon = leftIcons.members[i];
			if (icon == null) continue;
			
			final depth:Float = (lastLeft - i - 0.5) * together;
			icon.x = barPlayer.x - icon.frameWidth - 20 - ICON_CASCADE_X * depth - 30 * together;
			icon.y = baseY + cascadeY * depth;
		}
		
		final lastRight:Int = rightIcons.members.length - 1;
		for (i => icon in rightIcons.members)
		{
			if (icon == null) continue;
			
			final depth:Int = lastRight - i;
			icon.x = barPlayer.x + barPlayer.width + 20 + ICON_CASCADE_X * depth;
			icon.y = baseY + cascadeY * depth;
		}
	}
	
	override function beatHit()
	{
		var playerSinging:Bool = false;
		var opponentSinging:Bool = false;

		if(parent.boyfriend.getAnimName().startsWith("sing")) playerSinging = true;
		if(parent.dad.getAnimName().startsWith("sing")) opponentSinging = true;

		if(singingOverride[0] != null) playerSinging = singingOverride[0];
		if(singingOverride[1] != null) opponentSinging = singingOverride[1];

		if(playerSinging)
		{
			rightIcons.forEach(function(icon:HealthIcon){
				icon.scale.set(icon.baseScale * 1.1, icon.baseScale * 1.1);
			});	
			
		}
		else
		{
			if(curBeat%2 == 0)
				rightIcons.forEach(function(icon:HealthIcon){
					icon.scale.set(icon.baseScale * 1.1, icon.baseScale * 1.1);
				});	
		}

		if(opponentSinging)
		{
			leftIcons.forEach(function(icon:HealthIcon){
				icon.scale.set(icon.baseScale * 1.1, icon.baseScale * 1.1);
			});	
		}
		else
		{
			if(curBeat%2 == 0)
				leftIcons.forEach(function(icon:HealthIcon){
					icon.scale.set(icon.baseScale * 1.1, icon.baseScale * 1.1);
				});	
		}

		leftIcons.forEach(function(icon:HealthIcon){
			icon.updateHitbox();
		});
		rightIcons.forEach(function(icon:HealthIcon){
			icon.updateHitbox();
		});	

		if(curBeat%4==0)
		{
			barPlayer.scale.set(BAR_SCALE+0.01,BAR_SCALE+0.01);
		}

		rankSpr.angle = 10 * (curBeat % 2 == 0 ? 1 : -1);
		rankSpr.scale.set(rankSpr.scale.x + 0.05, rankSpr.scale.y + 0.05);
	}
	
	override function onCharacterChange()
	{
		changeHealthBarColors();
		iconbf.changeIcon(parent.boyfriend.healthIcon);
		iconopp.changeIcon(parent.dad.healthIcon);
	}
	
	
	override function popUpScore(daRating:funkin.game.Rating, combo:Int, note:funkin.objects.note.Note) {
		if (note.isSustainNote) return;

		if(ClientPrefs.scoreZoom)
		{
			if (!note.hitCausesMiss) {
				rankSpr.visible = true;
				scoreIcon.scale.set(STAT_POP_X, STAT_POP_Y);
			} else {
				missIcon.scale.set(STAT_POP_X, STAT_POP_Y);
			}
		}

		if (ClientPrefs.hideHud || !ClientPrefs.showRatings) return;

		parent.scripts.call('onPopUpScore', [note, daRating, ratingGraphic, null]);

		FlxTween.cancelTweensOf(ratingGraphic);
		FlxTween.cancelTweensOf(ratingGraphic.scale);

		ratingGraphic.loadGraphic(Paths.image('ui/ratings/' + getRatingName(daRating)));
		ratingGraphic.alpha = 1;
		ratingGraphic.scale.set(RATING_SCALE, RATING_SCALE);
		ratingGraphic.updateHitbox();

		ratingGraphic.screenCenter(X);
		ratingGraphic.y = getStrumCenterY() - ratingGraphic.height / 2;

		ratingGraphic.scale.set(RATING_SCALE * RATING_POP, RATING_SCALE * RATING_POP);
		FlxTween.tween(ratingGraphic.scale, {x: RATING_SCALE, y: RATING_SCALE}, 0.5, {ease: FlxEase.expoOut});
		FlxTween.tween(ratingGraphic, {alpha: 0}, 0.5, {startDelay: Conductor.stepCrotchet * 0.01, ease: FlxEase.expoOut});

		FlxTween.cancelTweensOf(comboText);
		FlxTween.cancelTweensOf(comboText.scale);

		comboText.text = Std.string(combo);
		comboText.alpha = 1;
		comboText.scale.set(1, 1);
		comboText.updateHitbox();
		comboText.x = 0;

		if (ClientPrefs.downScroll) comboText.y = getStrumCenterY() - 20;
		else comboText.y = getStrumCenterY() + 20;

		comboText.scale.set(RATING_POP, RATING_POP);
		FlxTween.tween(comboText.scale, {x: 1, y: 1}, 0.5, {ease: FlxEase.expoOut});
		FlxTween.tween(comboText, {alpha: 0}, 0.5, {startDelay: Conductor.stepCrotchet * 0.01, ease: FlxEase.expoOut});

		parent.scripts.call('onPopUpScorePost', [note, daRating, ratingGraphic, null]);
	}

	override function cachePopUpScore() {
		for (name in ratingNameMap) Paths.image('ui/ratings/' + name);
	}

	function getRatingName(daRating:funkin.game.Rating):String {
		final img:String = daRating.image;
		if (ratingNameMap.exists(img)) return ratingNameMap.get(img);
		return img;
	}

	function getStrumCenterY():Float {
		final strums = parent.playerStrums;
		if (strums != null && strums.members[0] != null) {
			final s = strums.members[0];
			return s.y + s.height / 2;
		}
		return (ClientPrefs.downScroll ? FlxG.height - 150 : 50) + 160 * 0.7 / 2;
	}
}