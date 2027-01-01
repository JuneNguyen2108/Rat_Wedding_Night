# Chapter 2, "Rạp Cưới Không Người" (The Wedding Tent Without People): level design
Source: `docs/plot/plot_v2.md`, Chapter 2, sections 1 to 11. Where the two differ, this wins. Playing time about 25 minutes, no jump in time except the waking.

## One idea carries the chapter: shut your eyes
Grandmother: a dream with open eyes is standing in a doorway, one foot on each side. So Dũng has two kinds of sight.
| Eyes | He sees | What it is good for | What it costs |
|---|---|---|---|
| open | the empty place | walking, reading, hands | he misses who is really there |
| shut | red light through the lids; whoever is there, black | hearing where a voice comes from; what happened here | every second something comes nearer; open too late and it has him |
One key (E, when nothing else is in reach; its own button on a telephone). They open again by themselves after 7 s. Shut eyes must always answer a question he has at that moment; open eyes are needed for the next step, so neither can be kept up.

## Seven scenes
| No. | Question that pulls him | What he does | What answers | Fright |
|---|---|---|---|---|
| 21 `c2_field` Mơ mở mắt | who plays in the red light? | walks to the gate, it never comes nearer; learns to shut his eyes and walk | each time he opens them he is nearer, and one more scarecrow has left its post | the six stand in a row behind the gate and make way |
| 22 `c2_tent` Rạp không người | whose voices? Where is Mum? | follows her voice between the tables with shut eyes | open: twelve tables, smoke over the soup, nobody. Shut: 99 guests. One table has five bowls and his name | at the third look every head has turned to him |
| 23 `c2_eyes` Nhắm mắt, đếm đến mười | who is on the two photographs? | glass throws the light back; steps aside; a child's voice at his ear; counts, or turns round | two yellow eyes a hand above the ground. They rise, as wide as a door | run: the way out keeps being cloth |
| 24 `c2_held` Cửa bị giữ | out of here, now | awake. Pulls the door, tries the windows, cuts a hole | all bars are out and stand neatly by the wall. Something holds the door and gives when he gives. Red paper with ink on every door | an eye at the hole |
| 25 `c2_letters` Mười bốn lá thư | who shut us in, and what happened to them? | four letters send him to four places in his own house, and he looks at each with shut eyes | the cats on the wall; Dad and Mum at the chest in the loft; the basket of a child without a name; Mum, writing "với" | what sits on the beam above them; Mum's hand stops and she turns her head |
| 26 `c2_marks` Đèn soi chéo | who wrote the last letter? | lays the two letters over each other at the lamp; lifts the lamp and sees the scratches; follows them | one line is in another hand. All scratches run to the altar | each time he shuts his eyes there are more, and nearer |
| 27 `c2_names` Đứng ra mà nhận | what did we do? | both photographs fall; reads their backs; must name four cats at the four corners without looking at the wall | Vằn, Tro, Mực, Nhung. "The one who changed the word was my grandfather. The one who stands up is me" | the second shadow on the wall grows to the roof |
End: the lamps go out, a warm breath, a weight, he is drawn away over the floor; small feet with half a tail run after him. Card: Chapter Three, "Con Chuột Đuôi Cụt".

## What went wrong before, and the rule it became
| Fault (June's words in short) | Rule here |
|---|---|
| Small tasks without meaning | No task without a question he has just asked aloud. No fetching, cooking, tidying |
| "Pulled back to lie down and sleep" | He wakes once, and never lies down again |
| The same place and beat again | Scenes 21 to 23 are new places. In the house every scene uses another part: doors, loft and rooms, walls, altar |
| Nothing frightens | One fright per scene, prepared, each by other means; no two in a row by sound |
| The end has nothing to do with the story, neither has the monster | The threat is the cat from the first look to the last: eyes, a shoulder, a grip on the door, a shadow. It is never shown in full light. The end is the plot's own |
| Stuck, or no idea what to do | A hint after 18 s; help in the scene itself (a voice, a light); every scene played by bots that dawdle, turn round, refuse |
| Reading instead of playing | At most three lines of a letter at once, then something to do with them |
| Lag | One place in memory at a time; the guests are one mesh drawn 99 times; at most one lamp with shadows in the browser; under 3500 orders a picture |
| Thrown about by moving per picture | Every movement uses `dt`; tests also run at 500 pictures a second |

## Tension
`21` 2 3 4 **5** · `22` 3 5 4 6 **7** · `23` 5 6 7 **9** 8 · `24` 4 5 6 **8** · `25` 3 5 6 4 **8** · `26` 3 5 **6** · `27` 6 7 8 **10** 5

## The wedding tent (`tent.gd`, `art/tent.py`)
Red cloth on bamboo in the yard of the đình, lit from inside; gate of palm leaves with 迎婚 in wet ink; two red parasols upside down on poles. A path of 9 m, the tent 9 x 19 m. Twelve round tables of eight plastic chairs in two rows, the family table with five, the long table at the end. 95 + 4 guests = 99; his chair is the hundredth. One guest's chair is empty: he stands behind Dũng.

## Kept for later chapters
`c2_turned` (turned his head at the count: yes/no), `c2_names` (mistakes 0 to 3). Echoes from Chapter 1: `turned`, `opened_door`, `called_dad` change what Tí and Mum say to him in the tent.
Planted: the handwriting that copies (Tam Chân, Ch. 4), half a tail beside the basket (Cộc and the child, Ch. 6), slips of red paper that lock the house (Ch. 5), "it needs the name, not the life" (Ch. 6).
