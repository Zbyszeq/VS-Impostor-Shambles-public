var OPPONENT_FIELD = 1;
var EXTRA_FIELD = 2;
var KIND_EXTRA = 'melanie sing';
var KIND_DUET = 'both sing';
var MATCH_MS = 1;
var CLONE_SINGS = false;

var Q_TIME = 0;
var Q_LENGTH = 1;
var Q_DATA = 2;
var Q_TYPE = 3;
var Q_IS_SUSTAIN = 4;
var Q_IS_SUSTAIN_END = 5;
var Q_FIELD = 6;
var Q_GF = 7;
var Q_TAIL = 8;

function onCreatePost()
{
    if (PlayState.SONG.lanes <= EXTRA_FIELD) return;

    for (q in queueNotes)
        if (q[Q_TYPE] == KIND_EXTRA) return;

    var oppNotes = [];
    var extraNotes = [];
    for (q in queueNotes)
    {
        if (q[Q_FIELD] == OPPONENT_FIELD) oppNotes.push(q);
        else if (q[Q_FIELD] == EXTRA_FIELD) extraNotes.push(q);
    }

    var inDuet = [];
    for (e in extraNotes)
        inDuet.push(false);

    var lo = 0;
    for (o in oppNotes)
    {
        var time = o[Q_TIME];

        while (lo < extraNotes.length && extraNotes[lo][Q_TIME] < time - MATCH_MS)
            lo++;

        var found = false;
        var j = lo;
        while (j < extraNotes.length && extraNotes[j][Q_TIME] <= time + MATCH_MS)
        {
            if (extraNotes[j][Q_DATA] == o[Q_DATA])
            {
                inDuet[j] = true;
                found = true;
            }
            j++;
        }

        if (found) retype(o, KIND_DUET);
    }

    for (i in 0...extraNotes.length)
    {
        if (!inDuet[i]) queueNotes.push(cloneToOpponent(extraNotes[i]));
    }

    queueNotes.sort(function(a, b) {
        if (a[Q_TIME] < b[Q_TIME]) return -1;
        if (a[Q_TIME] > b[Q_TIME]) return 1;
        return 0;
    });
}

function onSpawnNote(note)
{
    if (note.noteType == KIND_EXTRA)
    {
        note.setCustomColor([0xFF3C68CE, 0xFF89AAF5, 0xFF153D98]);

        if (!CLONE_SINGS)
        {
            note.noAnimation = true;
            note.noMissAnimation = true;
        }
    }
    else if (note.noteType == KIND_DUET)
    {
        note.setCustomColor([0xFF8B5C9C, 0xFFBDA5D2, 0xFF58317C]);
    }
    else if (!note.mustPress)
    {
        note.setCustomColor([0xFFDB506A, 0xFFF1A1B0, 0xFF9C2560]);
    }
}

function retype(q, kind:String)
{
    q[Q_TYPE] = kind;

    if (q[Q_TAIL] != null)
    {
        for (piece in q[Q_TAIL])
            piece[Q_TYPE] = kind;
    }
}

function cloneToOpponent(e)
{
    var tail = null;
    if (e[Q_TAIL] != null)
    {
        tail = [];
        for (piece in e[Q_TAIL])
            tail.push([piece[Q_TIME], piece[Q_LENGTH], piece[Q_DATA], KIND_EXTRA, true, piece[Q_IS_SUSTAIN_END], OPPONENT_FIELD, false, null]);
    }

    return [e[Q_TIME], e[Q_LENGTH], e[Q_DATA], KIND_EXTRA, false, false, OPPONENT_FIELD, false, tail];
}
