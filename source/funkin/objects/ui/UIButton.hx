package funkin.objects.ui;

import funkin.objects.ui.NineSliceElement;
import openfl.display.BlendMode;
import flixel.FlxObject;

enum Axis
{
    X;
    Y;
    XY;
}

enum ButtonType
{
    ICON_ONLY;
    TEXT_ONLY;
    BOTH;
}

enum ItemAlignment
{
    TEXT_ON_RIGHT;
    TEXT_ON_LEFT;
    TEXT_ABOVE;
    TEXT_BELOW;
    CENTER;
    RIGHT;
    LEFT;
}

class UIButton extends NineSliceElement
{
    public var shine:FlxSprite;
    var attachedText:FlxText;
    var icon:FlxSprite;

    final BUTTON_PADDING = 5;

    public var type:ButtonType;
    public var itemAlignment:ItemAlignment;

    private var curIcon:String = "";

    override public function new(x:Float, y:Float, daWidth:Int, daHeight:Int, path:String, ?type:ButtonType = BOTH)
    {
        super(x,y,daWidth,daHeight,path);
        this.type = type;

        if(type != ICON_ONLY)
        {
            attachedText = new FlxText(0, 0, 0);
            attachedText.setFormat(Paths.font("sus.ttf"), 16, FlxColor.WHITE, LEFT);
            attachedText.antialiasing = ClientPrefs.globalAntialiasing;
            add(attachedText);
        }

        shine = new FlxSprite().loadGraphic(Paths.image(path+"/shine"));
        shine.blend = ADD;
        shine.antialiasing = ClientPrefs.globalAntialiasing;
        add(shine);
        resize(daWidth, daHeight);

        if(type != TEXT_ONLY)
        {
            icon = new FlxSprite();
            icon.antialiasing = ClientPrefs.globalAntialiasing;
            add(icon);
        }
    }

    public function setAttachedText(str:String, ?size:Int = -1)
    {
        if(attachedText != null && type != ICON_ONLY)
        {
            if(size < 0) size = Std.int(c.height - BUTTON_PADDING);
            attachedText.size = size;
            attachedText.text = str;
            recalcItems();
        }
        else
            trace("setAttachedText: no text found! you absolutely sure this button has it?");
    }

    public function setIcon(spr:String)
    {
        if(icon != null && type != TEXT_ONLY)
        {
            curIcon = spr;
            icon.loadGraphic(Paths.image(assetPath+"/icons/"+spr));
            icon.updateHitbox();
            resize(swagWidth, swagHeight);
            recalcItems();
        }
        else
            trace("setIcon: no icon found! you absolutely sure this button has it?");
    }

    public function setAttachedTextColor(color:FlxColor)
    {
        if(attachedText != null)
            attachedText.color = color;
        else
            trace("setAttachedTextColor: no text found! you absolutely sure this button has it?");
    }

    public function setItemsAlignment(alignment:ItemAlignment)
    {
        if(type == BOTH)
        {
            if(alignment == CENTER || alignment == LEFT || alignment == RIGHT)
                trace("setItemsAlignment: this button is of BOTH type. use a correct item alignment.");
            else
                itemAlignment = alignment;
        }
        else
        {
            if(alignment != CENTER && alignment != LEFT && alignment != RIGHT)
                trace("setItemsAlignment: this button isn't of BOTH type. use a correct item alignment.");
            else
                itemAlignment = alignment;
        }
        recalcItems();
    }

    function recalcItems()
    {
        if(itemAlignment != null)
        {
            switch(itemAlignment)
            {
                case TEXT_ON_LEFT:
                {
                    attachedText.alignment = LEFT;
                    attachedText.setPosition(c.x + BUTTON_PADDING,c.y + (c.height - attachedText.height) / 2);

                    icon.setPosition(c.x + c.width - icon.width - BUTTON_PADDING, c.y + (c.height - icon.height) / 2);
                }
                case TEXT_ON_RIGHT:
                {
                    attachedText.alignment = RIGHT;
                    attachedText.setPosition(c.x + c.width - BUTTON_PADDING - attachedText.width, c.y + (c.height - attachedText.height) / 2);

                    icon.setPosition(c.x + BUTTON_PADDING, c.y + (c.height - icon.height) / 2);
                }
                case TEXT_ABOVE:
                {
                    attachedText.alignment = CENTER;
                    attachedText.setPosition(c.x + (c.width - attachedText.width) / 2, c.y + BUTTON_PADDING);

                    icon.setPosition(c.x + (c.width - icon.width) / 2, c.y + c.height - icon.height - BUTTON_PADDING);
                }
                case TEXT_BELOW:
                {
                    attachedText.alignment = CENTER;
                    attachedText.setPosition(c.x + (c.width - attachedText.width) / 2, c.y + c.height - BUTTON_PADDING - attachedText.height);

                    icon.setPosition(c.x + (c.width - icon.width) / 2, c.y + BUTTON_PADDING);
                }
                case LEFT:
                {
                    if(attachedText != null)
                    {
                        attachedText.alignment = LEFT;
                        attachedText.setPosition(c.x + BUTTON_PADDING, c.y + (c.height - attachedText.height) / 2);
                    }
                    if (icon != null)
                        icon.setPosition(c.x + BUTTON_PADDING, c.y + (c.height - icon.height) / 2);
                }
                case RIGHT:
                {
                    if(attachedText != null)
                    {
                        attachedText.alignment = RIGHT;
                        attachedText.setPosition(c.x + c.width - BUTTON_PADDING - attachedText.width, c.y + (c.height - attachedText.height) / 2);
                    }
                    if (icon != null)
                        icon.setPosition(c.x + c.width - icon.width - BUTTON_PADDING,c.y + (c.height - icon.height) / 2);
                }
                case CENTER:
                {
                    if(attachedText != null)
                    {
                        attachedText.alignment = CENTER;
                        attachedText.setPosition(c.x + (c.width - attachedText.width) / 2, c.y + (c.height - attachedText.height) / 2);
                    }
                    if(icon != null)
                        icon.setPosition(c.x + (c.width - icon.width) / 2, c.y + (c.height - icon.height) / 2);
                }
                default:
                    trace("looks like the item alignment is a bit cooked. can you check it?");
            }
        }
    }

    override function resize(daWidth:Int, daHeight:Int)
    {
        super.resize(daWidth, daHeight);
        var padding = 50 * elementScale;

        if(icon != null && itemAlignment != null)
        {
            switch(itemAlignment)
            {
                case TEXT_ON_LEFT, TEXT_ON_RIGHT:
                {
                    var availableWidth = c.width - attachedText.width - BUTTON_PADDING * 3;
                    var availableHeight = c.height - BUTTON_PADDING * 2;
                    var targetSize = Math.min(availableHeight, availableWidth);
                    targetSize = Std.int(Math.max(0, targetSize));

                    if(availableWidth < availableHeight)
                        icon.setGraphicSize(targetSize);
                    else
                        icon.setGraphicSize(-1, targetSize);
                    icon.updateHitbox();
                }
                case TEXT_ABOVE, TEXT_BELOW:
                {
                    var availableHeight = c.height - attachedText.height - BUTTON_PADDING * 3;
                    var availableWidth = c.width - BUTTON_PADDING * 2;
                    var targetSize = Math.min(availableHeight, availableWidth);
                    targetSize = Std.int(Math.max(0, targetSize));

                    if(availableWidth < availableHeight)
                        icon.setGraphicSize(targetSize);
                    else
                        icon.setGraphicSize(-1, targetSize);
                    icon.updateHitbox();
                }
                default:
                    var availableHeight = c.height - BUTTON_PADDING * 2;
                    var availableWidth = c.width - BUTTON_PADDING * 2;
                    var targetSize = Math.min(availableHeight, availableWidth);
                    targetSize = Std.int(Math.max(0, targetSize));

                    if(availableWidth < availableHeight)
                        icon.setGraphicSize(targetSize);
                    else
                        icon.setGraphicSize(-1, targetSize);
                    icon.updateHitbox();
            }
        }

        if(shine != null)
        {
            shine.setPosition(c.x + padding, c.y);
            shine.setGraphicSize(Math.max(0, c.width - padding * 2), c.height);
            shine.updateHitbox();
        }
        recalcItems();
    }

    override function changePath(newPath:String)
    {
        if(this.assetPath == newPath)
            return;
        super.changePath(newPath);

        shine.loadGraphic(Paths.image(newPath + "/shine"));
        if(type != TEXT_ONLY)
            setIcon(curIcon);
        resize(swagWidth, swagHeight);//seems redundant but trust me not having this line right here caused me a lot of headaches
    }
}