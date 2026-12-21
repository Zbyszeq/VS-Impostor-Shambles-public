import funkin.api.DiscordClient;

//a little map, just so we don't have to use the song name as the asset name
var songCoverMap:Map<String, String> = [
    "overgrown" => "alora_melanie"
];

var currentKey:String = "icon";

function onCreatePost()
{
    var songLowercase:String = PlayState.SONG.song.toLowerCase();
    if(songCoverMap.exists(songLowercase)) currentKey = songCoverMap.get(songLowercase);
}


function onUpdate()
{
    //listen here, you little shit. If you're not gonna cooperate by switching to the fucking icon every time, I'll force your compliance.
    if(DiscordClient.getLargeImageKey() != currentKey)
    {
        DiscordClient.changeLargeImage(currentKey, PlayState.SONG.song);
        //trace("Cowardly refusing to keep the RPC icon correct. Re-setting...");
    }
        
}