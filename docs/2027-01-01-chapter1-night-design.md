# Chapter 1, scenes 16 to 20: one night, five bowls

Replaces the chores and the lying-down rounds (his criticism of 2027-01-01: no goal, no fear, dragged to bed again and again, an ending that had nothing to do with the story).

**Rule of the night** (plot: "the offering must be willing"): nothing is ever done to him that he did not reach for himself. Each scene lures his hand to one thing; what answers is close, and different every time.
**Clock**: five bowls on the tray. Each time he comes back one more has been eaten. The fifth is his own.
**Never again**: lying down, lists of chores, the band only going round outside, a scare by something that is not in the story.

| | Wants | Lure | His own hand | What answers | Lasts |
|---|---|---|---|---|---|
| 16 Năm cái bát `c1_home` | his family | warmth under the food cover; three knocks, as Tí knocks at hide and seek | lifts the cover; goes after the knocks; opens the rice bin | four bowls are stone, the fifth steams. The cradle rocks. Tí's lines: "it calls in Mum's voice, do not answer". The bin is empty, and the three knocks come from behind his head | 4 min |
| 17 Hai tấm ảnh `c1_altar` | who is eating | chopsticks scraping a bowl; incense somebody has lit | goes to the altar | a third frame with no photograph, his own face in the glass; Grandmother's eyes have moved: she looks past him. The second bowl. The wedding is at the gate | 2.5 min |
| 18 Dưới gầm giường `c1_chores` | not to be seen | Grandmother's words: lamp out, under the bed, count the feet | blows out the lamp, crawls in | the bar slides back by itself. Seven pairs of feet, tails on the floor, Dad's sandals, Dad's cough. He may call. Something bends down. Seven came in, six go out: the seventh was lying on the bed above him | 3.5 min |
| 19 Đừng quay đầu `c1_rounds` | out | the open gate, nine metres away | walks through the gate | the gate leads out of his own front door. Each time more walks behind him; red light throws their shadows past his. Mum calls. Turning the head costs a lap | 2.5 min |
| 20 Bát thứ năm `c1_voice` | Mum | her voice at the door: "open", and the same voice at his ear: "do not open" | opens or not; then sits down on the fifth stool | the family sits with their backs to him. Chopsticks stand upright in his bowl. The third photograph is his. Three matches. The red cloth | 4 min |
| End `c1_end` | | | | he is led by small hands along the field, red cloth over his head. Card "Chương Hai" (Chapter 2 opens in that dream) | 25 s |

## Pacing (0 calm, 10 worst)
`16` 2 3 2 4 5 **7** · `17` 4 3 5 **6** · `18` 6 7 8 **9** 3 **8** · `19` 5 6 7 **8** 7 · `20` 3 6 7 4 8 **10** · `end` 6
After every peak there is a stretch in which nothing happens, never the same length. No two peaks use the same means: sound behind him, a face that moved, something close and low, a crowd at his back, a face he loves.

## Layout
```
        altar (0,-5)            Tí's bed (3,-4.8)      side door (4.7,-3.7) > passage > kitchen, rice bin (8,-4.4)
parents (-3.2,-4)   |   tray (0.9,-2.1)
Thắm, cradle (-2.5,-2)  |                 his bed (4.2,-1.2)   <- he lies under it and sees tray and front door
        front door (0,0)
        yard, washing line (-2.7,3)
        gate (0,9)  ... leads back to (0,0)
```

## Rules for building it
- No scene waits without a hint (18 s). Doors and beds that he refuses happen by themselves after about 25 s; only the fifth stool never does.
- Turning round in 19 costs at most two laps, then he is let through.
- The rats are never shown whole: feet, hems, tails, one paper mask, eyes, shadows. (Before: eyes only.)
- What he sees in 20 is a vision: in Chapter 2 the bowls, the third frame and the bars are as they were.
- A jump scare is at most about 8 dB over its scene, and there are four: the bin, the mask, the yard of eyes (only if he turns), Mum's face.
- Saved: `opened_door` yes/no, `called_dad` yes/no, `turned` 0 to 2.
