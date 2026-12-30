# The valley of Làng Bồ Hóng: land, light, plants, weather

For Chapter 1 and later. Written 2026-12-30. Houses, people and rituals are in `2026-12-30-village-research.md`.

| Mark | Means |
|---|---|
| link | I opened that source and read it there |
| **[S]** | Only seen in a search summary. Probably right, not proved |
| **[M]** | Comes from our own model or calculation (`docs/reference/terrain/terrain_plan.py`) |
| **[E]** | My estimate or common knowledge |
| **[?]** | Not found |

Contents: 1 One page · 2 The place · 3 Map and distances · 4 How the player walks it · 5 Sun and moon · 6 Rice · 7 Plants · 8 Weather, landslide, mist · 9 Sound · 10 Colours · 11 How to build it · 12 Invented or not verified

## 1. One page

A closed limestone valley. One road in, over a low saddle in the east. A stream comes in from the south and **disappears into a cave** in the north. The water has a way out. The people do not.

| # | What makes it feel true | Section |
|---|---|---|
| 1 | Two kinds of mountain: soft round green hills where he comes in, straight grey walls behind the village | 2 |
| 2 | The floor is flat as a table. The wall starts almost at once, with no slow slope | 2 |
| 3 | The rock walls hide the sun early. **At the bridge the sun is gone by about 16:40**, sunset itself is 18:11 | 5 |
| 4 | So the valley has a very long shadow time: bright sky, no sun, no shadows on the ground | 5 |
| 5 | Rice ripe in the first days of September is **early** for this region. Use it as the first wrong thing | 6 |
| 6 | The kapok tree has green leaves and **no red flowers** in September | 7 |
| 7 | A thorny hedge hides the village. The first view of the roofs is from the bridge | 3 |
| 8 | August 2006 really had deadly floods and landslides in the north, so the blocked road is right | 8 |
| 9 | A nearly full moon is already up when it gets dark. Clouds must hide it when we want black | 5 |

## 2. The place

**Where.** Not a real village. It borrows from the limestone belt in and around Hòa Bình province. Lạc Sơn district there is described as mainly limestone mountains, with the Bưởi river ([Wikipedia](https://en.wikipedia.org/wiki/L%E1%BA%A1c_S%C6%A1n_district)).
For sun and moon I used 20.65° N, 105.35° E.

**Is a closed valley with a vanishing stream real? Yes.**

| Form in our valley | Real example |
|---|---|
| Closed, flat-floored valley (polje), dry valleys, sink holes (ponors) | All three are described, with photographs, at Tam Điệp, Ninh Bình ([VNU Journal, 2010](https://js.vnu.edu.vn/EES/article/view/1784/1691)) |
| A river that goes underground and comes out elsewhere | The Nậm La, Sơn La: a "blind river" with swallow holes and a spring farther east ([Liège University](https://orbi.uliege.be/handle/2268/3307)) |
| Limestone beside clay-rich and sandy rock | Same VNU article |
| Terraced rice, Mường villages among fields | Tân Lạc and Miền Đồi, Hòa Bình ([Việt Nam News](https://vietnamnews.vn/life-style/984939/golden-rice-fields-in-full-bloom-in-hoa-binh-province.html)) |

**Trung du and limestone together.** The draft says midlands *and* rock walls. That works at the border of the two: rounded shale hills in the east and south, limestone in the west and north **[E]**.
It also tells the story: he comes down from the open, ordinary side towards the closed side.

**Soil [E]:** red-yellow on the shale hills (the landslide), grey-brown wet clay in the paddies, dark crumbly earth in the cracks of the limestone.

## 3. Map and distances [M]

Drawings, all to scale: `plan_valley.png` (whole valley), `plan_chapter1.png` (the way in), `sections.png` (cuts through it), `sight.png` (how large things look at 480 x 360).
Origin = middle of the stone bridge. x = east, y = north, z = up, in metres. The bridge deck is z 0.

| Stretch | Metres | Seconds at 1.6 m/s |
|---|---|---|
| Saddle to the foot of the slope, hairpins between terraces | 356 | 222 |
| Field banks | 341 | 213 |
| Along the ditch | 41 | 26 |
| Kapok tree, slope, thorny hedge | 75 | 47 |
| Stone bridge | 9 | 6 |
| Bridge to gate | 17 | 11 |
| **Saddle to gate** | **840** | **525 (8 min 45 s)** |
| Gate to đình | 201 | 126 |
| Village to the cave (later chapters) | 457 | 286 |

| Thing | Position | Size |
|---|---|---|
| Rice field | x 74 to 365 | 11 ha = 30.5 mẫu (the plot says 30 mẫu) |
| Terraces, east slope | x 365 to 585 | 4.7 ha, steps of 1.2 m |
| North paddies | | 6.8 ha |
| Valley floor | | 30.5 ha |
| Kapok tree | (66, 9) | 27 m |
| Shrine base | (36, 41) | behind the thorny hedge |
| Village gate / đình | (-22, 0) / (-222, 6) | |
| Scarecrows | (92,-132) **(130, 53)** (212,-165) (214,168) (345,-96) (348,112) | 1.9 m |
| Cat pits | East (60,15), North (-138,118), West (-268,22), South (-128,-104) | |
| Grave mound (gò mả) | (262,-176) | 5.5 m high |
| Cave / sink hole | (-212, 398) / (-22, 428) | |
| Núi Trọc | (-152, 272) | 96 m, stands alone |
| Rock walls | west and north | 60 to 235 m |

Changed today: one scarecrow was moved to (130, 53), 3 m from the bank, because the design needs one that he passes closely.

**The edge of the village** (plot check 5.3) is the ditch and the stream, not the gate. The east pit lies between ditch and bridge. So the four corners are not all inside the bridge. If the plot check's fix is used ("the edge is the bridge"), the east pit must move to about (-14, 30).

## 4. How the player walks it

840 m is right for the land and too long for play. The design draft wants about 320 m. Both can be true:

| Part | From, to | Metres | What happens |
|---|---|---|---|
| Fade "Còn 2 km. 17:10" | | | He has walked over the saddle |
| **Stretch 1** | Landslide at the last hairpin (424,-44), 8 m above the field, to the foot (365, 0) | 76 | Landslide, valley opens, he counts the scarecrows. All six are visible from here **[M]** |
| Short fade, 1.5 s | Over the middle of the field | 233 | Lower light when it comes back |
| **Stretch 2** | Field bank (188, 56) to the gate | 251 | Sickle, scarecrow 2, ditch, tree, hedge, bridge, gate |
| **Walked** | | **327** | 3 min 25 s without stops, about 10 min with everything |

The whole field stays built and visible, only the crossing is cut. *Other way:* no fade, 560 m, about 2½ minutes more walking with little to find.

**The bridge.** The model has 9.2 m, the draft had 26 m. Keep 9.2: three spans of about 3 m made of stone slabs suit a stream 6 m wide **[E]**.
The draft lets the light die on the bridge, and 6 seconds are too short for that. So the light falls **from the gap in the thorny hedge (34,-1) to the far end of the bridge: 39 m, 24 s**. The last 17 m to the gate are dark.

**What he sees when**

| Place | In view | Hidden |
|---|---|---|
| Last hairpin | Field, six red dots, the tree, rock wall, Núi Trọc | The village, behind the hedge: only the đình roof line could show; keep it covered by bamboo |
| Field bank | Tree, scarecrow 2 | Village |
| Kapok tree | Path into the hedge | Shrine, unless he takes the side path |
| Bridge | Black roofs, gate, for the first time | |

## 5. Sun and moon, 5 September 2006 [M]

Calculated for this valley, with our hills as the horizon. Good to a few minutes for the sky, less exact for the hills.

| Place | Direct sun gone |
|---|---|
| House yard | 16:28 |
| Bridge | 16:39 |
| Kapok tree (foot) | 16:46 |
| Field | 17:07 |
| Saddle | 17:37 |

| Sky | Time |
|---|---|
| Sunset, flat horizon | 18:11 |
| Faces hard to see (end of civil dusk) | 18:33 |
| Nearly full dark (nautical dusk) | 18:59 |
| Moon rises, 92 % lit | 16:29, in the east, behind him |
| Moon clears the hills, seen from the bridge | 17:29 |
| Moon at 19:00 / 22:00 / 0:00 | 29° up, south-east / 48°, south / 40° |
| Moon sets | 03:44 on 6 September |

**What this changes in the design**
- 17:10, valley view: the field has just gone into shadow, the eastern hills **behind** him still glow. Turning round is warm, going on is grey.
- 18:00, kapok tree: no "last sun on the crown". Instead the tree is a dark shape on a bright yellow-grey sky.
- 18:30, bridge: right for the last light.
- From 18:55 the moon would light the lane well. Heavy cloud is needed, with one gap we open when the yard must be seen (H2).
- The wedding night, 7 September: full moon. In Vietnam the partial eclipse runs from 01:06 to 02:36 on the 8th, deepest at 01:51 ([Wikipedia](https://en.wikipedia.org/wiki/September_2006_lunar_eclipse), times + 7 h).

## 6. Rice

| Fact | Source |
|---|---|
| Phú Thọ (next province), 5 September 2023: 94 % of the main-season rice was in ear, no rice harvest reported yet; the report talks of rice "firm green to ripe" and of draining fields | [Phú Thọ agriculture office](https://sonnmt.phutho.gov.vn/sites/default/files/2024-05/2023_9_7_7_17_47_638296678678212612_bctd_ky_05.9.2023.pdf) |
| Mai Châu, Hòa Bình, 23 October 2022: only about 20 % cut | [Trang trại Việt](https://trangtraiviet.danviet.vn/nong-dan-hoa-binh-thu-hoach-lua-mua-gieo-trong-vu-dong-20221023075016739-d55390.html) |
| Lào Cai highlands: early main-season rice is cut from the end of August | [Báo Lào Cai](https://baolaocai.vn/nong-dan-vung-cao-hoi-ha-vao-vu-thu-hoach-lua-mua-post347041.html) **[S]** |

**So:** over-ripe, falling rice on 5 September is possible for an early variety, but **a month too early** for most fields here. Do not hide this. Dũng is a village boy, he would notice:
"Mới đầu tháng Chín mà đã chín rạp?" / *Flat with ripeness, and it's only the start of September?* It costs nothing and is the first thing that is wrong.

**On the ground at harvest [E]:** cut bundles laid across the stubble, banana string or split bamboo ties, sickle, carrying pole with two pointed ends, nón, water flask, plastic sandals on the bank, buffalo prints, small red-brown puddles, snail eggs (pink) on stems.
**Uncut too long [E]:** stems lie in one direction in patches, green shoots from fallen grain, grey mould at the bottom. Normally it would be full of sparrows and munias. Here there are none.

## 7. Plants

| Plant | In September | Use |
|---|---|---|
| Cây gạo (*Bombax ceiba*) | Leaves with about 6 fingers; leaves fall in winter, red flowers come in spring before the new leaves ([Wikipedia](https://en.wikipedia.org/wiki/Bombax_ceiba)). "Hoa gạo nở vào tháng ba" ([Pháp Luật](https://baophapluat.vn/huyen-tich-ve-ma-cay-gao-post437602.html)) | Green, not red. Thick knots on the trunk, thorns on young bark. The red paper is the only red on it |
| Dứa gai / dứa dại (*Pandanus*) | Always green. About 3 to 4 m high, thorny leaves 1 to 2 m long ([Vinmec](https://www.vinmec.com/vie/bai-viet/cay-dua-dai-tri-benh-gi-vi)). It says the plant likes salty ground near the coast, so a hedge of it this far inland is unusual **[E]**; the plot asks for it, and a wild mountain kind is a fair excuse | The wall that hides the village and the shrine |
| Bamboo | Green, yellow leaves on the ground | Around the village, behind the gate |
| Banana, areca, betel, persimmon | Green; persimmons small and hard | Yards |
| Wild taro, water hyacinth, ferns, moss | Full | Ditch, stream, bridge |
| Limestone: small trees and creepers in cracks, bare grey rock between | | Walls: grey first, green as spots |
| Shale hills: acacia, tea, grass, bare red cuts | | East side, landslide |

## 8. Weather, landslide, mist

| Fact | Source |
|---|---|
| 21 August 2006: 40 dead or missing after floods and landslides, in many northern provinces | [VnExpress](https://vnexpress.net/40-nguoi-chet-mat-tich-do-mua-lu-2068630.html) |
| Same days: landslides killed five in Yên Bái, floods three in Phú Thọ | [VOV](https://english.vov.vn/en/society/heavy-rains-and-floods-cause-great-losses-for-provinces-32474.vov) |
| 29 July 2006: mudslide closes a road in Yên Bái, cleared in **one day** with bulldozers | [VOV](https://english.vov.vn/en/society/mountainous-regions-braced-for-landslides-flash-floods-32994.vov) |
| September in Hòa Bình: about 27 °C (24 to 30), 304 mm, 16 days with rain. Averages from 2009 on, probably computer model data | [WeatherAPI](https://www.weatherapi.com/history/september/q/hoa-binh-2718162) |
| Cloud in the high valley of Lũng Vân (Tân Lạc) comes in the evening and is gone by noon | [Đại Đoàn Kết](https://daidoanket.vn/an-tuong-lung-van-10184391.html). That valley is much higher than ours |

**The story detail in this:** a real road was cleared in a day. Ours has been closed for weeks and nobody has sent a machine. Old tyre marks end at the mud. Dũng can say it: "Sạt từ bao giờ mà không ai xúc?" / *How long has this been down? Nobody's cleared it?*

**Landslide, how it looks [E]:** a red tongue 8 to 12 m wide, wet and shiny in the middle, dry and cracked at the edge. Bamboo clumps slid down standing up. Root plates, broken concrete milestone, water running out below.

**Mist [E]:** at dusk a flat layer over the stream and paddies, knee to chest high, 10 to 20 m thick near the rock wall later in the night. It fits our tricks: it hides the low red glow and makes it larger.

**His visible breath** in the house is *not* weather. At 24 °C or more nobody sees his breath. That is why the moment works.

## 9. Sound [E]

| Where | Normal September evening | Our version |
|---|---|---|
| Hairpins | Cicadas, wind in acacia, far motorbike | Normal. The last normal place |
| Field | Sparrows, frogs from about 18:00, water in the ditch, dry rice | Insects only behind him. No birds, no frogs |
| Kapok tree | Leaves, a bulbul or a cuckoo | One echo, late |
| Bridge | Stream over stones, many frogs, first crickets | Normal and loud, so that the cut at the gate is felt |
| Village | Dogs first of all, then televisions, pigs, pots, children | Nothing, then the band |

The strongest true sound to take away is **the dogs**. Nobody walks into a northern village in the evening without a dog barking.

## 10. Colours for textures [E]

| Thing | Day | Dusk |
|---|---|---|
| Ripe rice | `#B8963A` `#8D7430` | `#5E5A44` |
| Rice stems, wet foot | `#6B6A32` | `#3A3D2C` |
| Red cloth, new | `#A5201C` | `#7E1D1C` (stays the brightest thing) |
| Limestone | `#8A8E86` `#5F665F` | `#3E4546` |
| Limestone water stains | `#3B3F3A` | `#232727` |
| Shale hills, green | `#55663A` | `#2E382C` |
| Landslide mud | `#8E4A2B` `#6A3520` | `#46291F` |
| Paddy mud | `#5B5142` | `#35322B` |
| Sky | `#D9DAD2` | `#A9A78F` to `#3C434A` |

## 11. How to build it

| Layer | Distance from the path | How |
|---|---|---|
| Near | 0 to 12 m | Real ground from `z_at(x, y)`, objects, rice as crossed cards about 0.95 m high |
| Middle | 12 to 80 m | Ground, rice as rows of large cards, scarecrows as real models |
| Far | 80 to 700 m | One low mesh from the same height function (12 to 20 m squares), painted 512 px textures |
| Sky line | | Rock walls keep their real outline: from the bridge they stand 11 to 23° high all round **[M]** |

- `terrain_plan.py` needs numpy, scipy and matplotlib. Blender has numpy, not always scipy: run the script outside once and save the heights to a file for Blender.
- `sight.png` shows that a scarecrow at 160 m is only a few pixels high. The red must be flat and bright, with no pattern. The slow zoom in B3 is needed.
- Collision only on the path, 4 m to each side, and the shrine side path. Deep mud and water turn him back, no invisible wall in the open.
- Two levels: `road` (stretch 1 and 2, tree, shrine, bridge, gate) and `village_lane`. The far mesh is shared.
- Check with `--bench`. The field is the first really wide place in the game, and the weak laptop was never measured.

## 12. Invented, or not verified

| Thing | State |
|---|---|
| The village, Mường Khoang, Núi Trọc, the exact valley | Invented |
| Drains that take such a stream without flooding the valley every August | Real ones do flood. A chance for later: flood line on the đình steps **[E]** |
| Rice dates for Hòa Bình in 2006 itself | Not found |
| Soil types of Hòa Bình | No source for this province, so section 2 is an estimate |
| Real weather on 5 September 2006 | Not found. Cloudy with gaps is our choice |
| Free reference photographs of the land | Not collected: Wikimedia refused further requests today. Search there for "Mai Chau rice field", "Pù Luông" |
| Position of the borders between limestone and shale | Invented, only plausible |
