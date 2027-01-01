"""Plot, second version: the draft with every hole from docs/2026-12-30-plot-check.md closed.   python -X utf8 docs/plot/make_v2.py
The draft (plot_draft.md / .docx) is never changed. Each entry: (number in the plot check, old text, new text)."""
import re, pathlib
D = pathlib.Path(__file__).parent; s = (D/"plot_draft.md").read_text(encoding="utf-8"); log = []; bad = []
def r(why, a, b, n=1):
    global s
    if s.count(a) != n: bad.append((why, a, s.count(a))); return
    s = s.replace(a, b); log.append((why, a, b))
def after(why, a, b): r(why, a, a + b)
# ---------- the overview ----------
r("bối cảnh", "Thời gian mơ hồ, khoảng những năm chín mươi", "Tháng Chín năm 2006, năm Bính Tuất có hai tháng Bảy")
r("D5", "Làng làm theo, ba kỳ liền.", "Làng làm theo, ba kỳ liền (1970, 1982, 1994), mỗi góc mỗi kỳ một con, ba con chung một hố, chung một cái tên. Mỗi kỳ hang đá vẫn gửi một con vào miếu, và làng vẫn khắc bia cho đẹp mặt; con ấy cũng xuống hố. Hắc Tuyền không biết. Tam Chân biết.")
r("D7", "Lễ vật phải tự nguyện. Mèo không bắt được hồn thứ một trăm. Hồn ấy phải tự bước qua cổng làng bằng chân mình.", "Lễ vật phải tự nguyện. Mèo không bắt được hồn thứ một trăm. Hồn ấy phải tự bước qua cổng làng bằng chân mình, ở lại đến đêm rằm, và tự tay viết tên. Thiếu một trong ba thì không tính; chữ ký trong mơ là bị cầm tay, nên không tính.")
r("P13", "Bỏ làng bốn năm không về", "Bỏ làng ba năm không về"); r("3.2", "| Bà nội, mất 9 năm |", "| Bà nội, mất 5 năm |")
r("D7", "Một cậu ấm nhát gan, cũng bị gả, cũng không ai hỏi ý.", "Một cậu ấm nhát gan. Biết hết, vẫn gật: đổi lấy sáu đứa hầu của mình được xóa tên khỏi sổ.")
# ---------- chapter 1 ----------
after("P1", "## Chương 1 — Thư Về\n", "\n> **Bản game.** Phần 1 và nửa đầu phần 2 (lá thư, cú điện thoại, chuyến xe) đã nằm trong phần mở đầu; Chương 1 bắt đầu lúc xe dừng ở ngã ba, gần bốn giờ chiều thứ Ba 5-9-2006, 13 tháng Bảy nhuận. Lời thoại đúng từng câu: `docs/chapter1_script.csv`. Đoạn văn dưới đây là truyện nền; chỗ nào khác thì theo bản game. Đêm trong nhà (cảnh 16 đến 20) là \"Năm cái bát\": `docs/2027-01-01-chapter1-night-design.md`; mâm cơm cuối và tấm khăn đỏ là ảo ảnh, Chương 2 mở ra trong giấc mơ ấy.\n")
r("D1", "Dấu bưu điện huyện thì có: Bưu cục Mường Khoang, 11-7. Hôm nay là mười bốn.", "Dấu bưu điện huyện thì có: Bưu cục Mường Khoang, ngày nhòe mất.")
r("P13", "Bốn năm ở Hà Nội, Lãm nhận", "Ba năm ở Hà Nội, Lãm nhận"); r("P13", "cho phép mình nghĩ suốt bốn năm", "cho phép mình nghĩ suốt ba năm"); r("P13", "sâu hơn cả bốn năm ở thành phố", "sâu hơn cả ba năm ở thành phố")
r("1.5", "chạy ba cây số vào làng", "chạy sáu cây số vào làng"); r("P2", "Xe khách chạy từ bốn giờ sáng, mười một tiếng, qua ba con đèo.", "Xe khách chạy từ chín rưỡi sáng, sáu tiếng rưỡi, qua ba con đèo.")
r("P4", '"Nhưng đường còn rộng mà bác, xe vào được —"', '"Cháu thấy đường còn rộng —"\n\n"Rộng đến chỗ sạt thôi. Xe không qua được. Người thì trèo được."')
r("1.2", "chị về ở cữ, mẹ có viết thế trong lá thư năm thứ nhất — có", "chị lấy chồng xa, đáng lẽ không ở đây — có")
after("1.2", "xếp thành chồng.", " Cậu nhìn chồng tã và không hiểu.")
r("1.1", "không có gì chạm vào nó trong rất nhiều tháng. Không có một chân hương nào. Không một cái nào mới.", "không có gì chạm vào nó cả tháng nay. Không có một chân hương nào. Không phải cháy hết: bị nhổ, từng cái, còn nguyên lỗ.")
r("3.2", "Bà nội mất chín năm", "Bà nội mất năm năm")
after("1.3", "Dưới cầu, con suối chảy đúng cái tiếng nó vẫn chảy.", " Bên kia cây gạo, chỗ cái miếu, chỉ còn cái nền đá trơ. Miếu đâu rồi?")
after("1.6", "Cậu đã quay đầu rồi.", " Và dưới đất, cạnh cái bóng của cậu, có thêm một cái bóng đi cùng nhịp.")
# ---------- chapter 2 ----------
r("P13", "trong bốn năm ở thành phố cậu đã học", "trong ba năm ở thành phố cậu đã học"); r("2.7", '"Đừng nói. Nó nghe tiếng. Nó không thấy, nó nghe."', '"Đừng nói. Nó nghe tiếng." Giọng rít rít, hụt hơi. Giọng thằng Tí.')
after("2.2", "trên cạnh giường, trên cái cối đá", " (và ở mặt trong cửa, sát đất, một mảnh giấy điều bằng ba đầu ngón tay; cậu cạy, móng tay cậu trượt đi như cạy vào đá)")
r("2.8", "Bố con đi họp làng về rồi", "Đêm trước mèo ngồi kín bờ tường nhà ông ấy, không con nào kêu. Bố con đi họp làng về rồi")
after("D3", "nhưng Khảm chết trước mất rồi.\"", "\n\n> Bên dưới còn một câu, mực khác: \"Sổ thiếu một tên thì lễ hụt, thừa một tên thì lễ hỏng.\"")
r("D1", "> 11 tháng 7.", "> 12 tháng 7.")
r("2.4", "> Nhà mình chỉ còn mẹ với", "> Ai qua cầu đá rồi cũng thấy mình lại đứng ở cổng. Nhà mình chỉ còn mẹ với")
r("2.1", "Đúng từng chữ, trừ một điều.\n\nLá này không có dòng cuối. Không có Mang theo cái gì của ông nội.", "Đúng từng chữ, trừ hai điều.\n\nLá này có chữ Mẹ. ở cuối; lá kia không. Và lá này không có câu Mang theo cái gì của ông nội.\n\nCậu soi hai tờ chồng lên nhau. Chữ khớp từng nét, như người ta đồ lại. Có ai đã chép.")
r("2.1", "Một ai đó đã lấy lá thư này ra khỏi cái hộp bánh bích quy dưới gầm giường.", "Một ai đó đã mở cái hộp bánh bích quy dưới gầm giường, chép lại lá thư này, rồi đặt nó về chỗ cũ.")
after("2.5", "ba tháng mới làm giấy. Mẹ để thế là có ý của mẹ.", "\n\nLãm cầm đèn sang buồng chị Thắm. Cái thúng vẫn ở đấy. Thúng không. Cậu gọi khẽ, không biết gọi thế nào, vì đứa bé chưa có tên.")
after("2.6", "Lãm đọc hết.", " Cậu nhớ ra một đêm. Cậu lên mười. Trẻ con cả xóm bị nhốt trong nhà ông Dậu, cửa cài ngoài, và có trống ở ngoài đồng. Sáng ra không ai nói gì. Mẹ rửa cái thuổng ở ao.")
r("1.1", "đã được dọn cách đây nhiều tháng", "đã được dọn cách đây gần hai tháng")
# ---------- chapter 3 ----------
r("3.1", "cái miếu mà bảy mùa cót nay chỉ còn là nền", "cái miếu mà từ mùa trước chỉ còn là nền"); r("D1", "Mười hai đêm trước, Lý trưởng đã gọi nó", "Từ trước rằm tháng trước, Lý trưởng đã gọi nó")
r("3.1", '"Mày có thấy cái miếu ấy bao giờ chưa?"', '"Mày có thấy trong miếu ấy có con mèo nào bao giờ chưa?"')
r("3.5", "Thứ nhất là cái gầm bàn thờ. Ở đấy", "Thứ nhất là cái bàn thờ: bát cơm ở trên, và cái gầm. Ở gầm ấy"); r("3.5", "đặt bát cơm nguội dưới gầm bàn thờ", "đặt bát cơm nguội lên góc bàn thờ")
after("5.6", '"Cái dây dắt ấy là đôi tân lang tân nương."', '\n\n"Còn cửa?" Cộc hỏi.\n\n"Cửa mở bằng tên," lão Mót nói. "Không phải bằng máu. Cho nên nó mới cần mực."')
# ---------- chapter 4 ----------
r("4.3", "cho đến mùa lúa thứ mười bảy", "cho đến mùa lúa thứ mười chín"); r("D8", "vào mùa lúa thứ tám, ở bờ mương phía Đông", "vào mùa lúa thứ tư, ở bờ mương phía Đông, cạnh bụi dứa gai")
r("D8", "Nhưng mười một mùa sau,", "Nhưng mười lăm mùa sau,"); r("D8", "hắn nhận ra con Bàn Tay đang nói to nhất trong đám đó có cái mùi của con Bàn Tay nhỏ đã ngồi đái ở bờ mương.", "hắn nhận ra trong đám đó có cái mùi của con Bàn Tay nhỏ đã ngồi đái ở bờ mương. Không phải nó. Già hơn, cùng một nhà. Con ấy ho, hai tiếng, khan, trước khi nói.")
r("D9", "Trong mỗi cái hố có một con mèo đen, và mỗi con đã được lấp đất", "Trong mỗi cái hố có ba con mèo đen, ba kỳ, con nọ trên con kia, và mỗi con đã được lấp đất"); r("D9", "Bốn con ấy không đi được qua cửa. Bốn con ấy ở lại", "Những con ấy không đi được qua cửa. Những con ấy ở lại")
r("4.6", "do bốn con mèo không tên dưới đất dạy", "do những con mèo không ai gọi tên dưới đất dạy"); r("D9", "Bốn con ấy dạy hắn một điều", "Những con ấy dạy hắn một điều")
after("4.4", "và cửa không nhận lễ sai.\n\nVà phải có cầu: hai hồn tự nguyện buộc vào nhau.", "\n\nLễ bị trả về thì cửa lấy chủ lễ.\n\nTên đã đọc đêm trước là đã trả, không đòi lại được. Chỉ cái viết trên vải đêm ấy mới trả về.")
r("4.1", '"Ngươi chưa lên đầu làng tháng này à?"', '"Ngươi thấy họ đập miếu trưa nay rồi mà. Còn ba mươi sáu năm trước nữa, có ai nói cho ngươi chưa?"')
after("D5", "Họ đốt bốn cái tên.", "\n\nBa trong bốn tấm ấy khắc tên những con chưa từng già. Tam Chân biết điều đó, vì hắn đã nằm trên chúng. Hắn chỉ nói một nửa: hắn để dành nửa kia đến khi Hắc Tuyền không còn quay lại được.")
after("4.5", "Chúng chỉ cần làm một việc: khiến người ta quay đầu lại.", " Chúng bám vào bốn cái hố như khói bám vào bếp: hố còn oan thì chúng còn.")
r("D1", '"Thiếu," Tam Chân nói. "Chín mươi chín."', '"Thiếu," Tam Chân nói. "Chín mươi chín. Rằm này hỏng rồi. Nhưng năm nay nhuận. Còn một rằm nữa."')
r("P13", '"Bốn mùa lúa không về.', '"Ba mùa lúa không về.')
r("D7", "bằng chân nó, không ai dắt, sau khi trời tối.\"", "bằng chân nó, không ai dắt, sau khi trời tối. Rồi nó phải ở lại đến rằm. Rồi nó phải tự tay viết.\"")
r("2.1", "và hắn đã chọn đúng một tờ.", "và hắn đã chọn đúng một tờ, trải nó cạnh một tờ giấy vở trắng, và đồ lại từng nét. Cả cái phong bì, theo nét chữ trên một phong bì cũ. Một cái cục chân thì không vẽ được nét thẳng; nên chữ run.")
after("2.3", "pha loãng, nên nhạt hơn:\n\n> Mang theo cái gì của ông nội.", "\n\nCũng thứ mực ấy, những đêm sau, hắn viết CỐNG lên hai tấm ảnh, viết bốn mảnh giấy dán cửa, viết NGHÊNH HÔN. Hắn học chữ trong lòng cụ Khảm, hồi hắn còn đủ bốn chân.")
r("D1", "Nên đêm sau, một con hầu của hang đá đem xuống gầm đình hai thứ", "Cái danh mục sáu món thì hắn đã cho đem xuống từ đầu tháng. Còn đêm hai mươi bảy, một con hầu của hang đá đem xuống gầm đình hai thứ nữa")
after("P8", "Có một loài đi sáu cây số trong đêm mà không ai nhìn thấy.", " (Có một con trong đám bóng đã đi theo lá thư ra tận Hà Nội, trong bóng cái thùng thư. Ở đấy người ta chỉ thấy một con mèo.)")
# ---------- chapter 5 ----------
r("D1", "cắm từ mười hai đêm trước", "cắm từ gần một tháng trước"); r("D1", "Mười hai đêm vừa rồi, mỗi đêm", "Từ tháng trước, mỗi đêm")
r("1.4", "đã cho cả làng ra hầm chính tập,", "đã cho cả làng ra hầm chính tập, rồi lên cả mặt đất đi vòng quanh các sân,"); r("D1", "trong mười hai đêm qua, cái thứ", "trong một tháng qua, cái thứ")
r("1.4", "bảy vòng một đêm — không phải ma.", "bảy vòng một đêm — tiếng kèn ấy không phải ma. Còn tiếng chân người đi theo kèn, tiếng ho, tiếng một người đàn bà gọi cửa, thì chuột không làm ra được. Cộc cũng nghe thấy những tiếng ấy. Nó không hỏi.")
after("5.2", "như nó đã vào bảy mùa cót.", " Mấy đêm nay phần cơm của nó cứ hụt vài hạt. Hỏi thì nó bảo: \"Việc riêng.\"")
r("D1", "buổi trưa ngày mười lăm tháng Bảy", "buổi trưa ngày rằm tháng Bảy nhuận")
r("P13", "Cậu đã có bốn năm ở Hà Nội để học", "Cậu đã có ba năm ở Hà Nội để học")
after("M2", '"Tao không đi," cậu nói với con chuột đuôi cụt. "Tao có việc."', "\n\nĐường sạt, đi bộ ra ngã ba thì tối mới gọi được ai, mà ai cũng phải đợi sáng mai mới trèo vào. Đến lúc ấy thì qua rằm rồi. Bốn cái hố thì không đợi.")
r("5.1", "Cậu lấy cái thuổng ở góc bếp, và cậu đi ra góc đồng phía Đông.", "Cái thuổng dựng cạnh cối đá ngoài sân. Lúc cậu cầm nó lên, trong bếp có tiếng gì khàn khàn, đều đều, như bản lề khô. Cửa bếp. Cậu đã tra dầu nó rồi mà. Cậu đi ra góc đồng phía Đông.")
r("5.7", "Trong sổ của ông nội cậu, bốn góc làng", "Trong những dòng sau khung ảnh, bốn góc làng")
after("5.3", "là chỗ bờ ruộng gặp bờ mương, cạnh cái bụi dứa gai.", " Cả bốn góc đều nằm bên trong cầu đá; cầu mới là bờ của làng, cổng chỉ là cổng.")
r("D9", "Trong cái hố ấy có một bộ xương nhỏ. Rất nhỏ — nhỏ hơn", "Trong cái hố ấy có ba bộ xương nhỏ, bộ nọ trên bộ kia. Rất nhỏ — nhỏ hơn"); r("D9", "Và bộ xương ấy không nằm thẳng.\n\nNó cong lại.", "Và không bộ nào nằm thẳng.\n\nCả ba cùng cong lại.")
after("D9", '"Vằn ơi."\n\n"Vằn ơi."\n\n"Vằn ơi."', "\n\nBa lần, cho ba con.")
r("D9", "Lãm đem bộ xương ấy đặt lại xuống hố, và cậu sửa cho nó nằm thẳng", "Lãm đem ba bộ xương ấy đặt lại xuống hố, và cậu sửa cho chúng nằm thẳng")
r("5.8", "Đến góc Bắc — Nhung — thì trời đã ngả,", "Ở góc nào cũng có một chân hương cũ cắm sẵn trong cỏ. Đã có người nhớ trước cậu. Bà Lẫm, chỉ có thể là bà Lẫm.\n\nĐến góc Bắc — Nhung — thì trời đã ngả,")
r("6.9", "bằng vải đỏ gặm từ sáu con bù nhìn", "bằng vải đỏ gặm từ một con bù nhìn"); r("6.9", "trên một cái mâm kê bằng nắp chai", "trên một cái mâm kê bằng mảnh ngói")
# ---------- chapter 6 ----------
after("5.5", "Rồi hai con mèo vào sân đình.", " Chỉ hai con. Lãm nhìn những chỗ tối dưới chân cột, và không chỗ nào động đậy. Bốn cái hố đã lấp lại; những cái bóng đã đi rồi.")
r("6.8", "Một chữ nho, bảy nét,", "Một chữ nho, mười nét,")
after("6.2", "Con mèo ba chân gõ cái cục chân xuống đất một tiếng.", " Rồi hắn chỉ tấm vải trước, hai con chuột sau. Viết đã, rồi thả. Lãm biết thế là không thật. Cậu không nói.")
r("6.1", "Đó là một câu nói dối, và nó là", "Cậu vừa đếm xong. Sổ thiếu một tên thì hụt, thừa một tên thì hỏng. Và có một đứa trẻ chưa bao giờ ở trong sổ, trong một cái thúng không có ai. Đó là một câu nói dối, và nó là")
r("6.0 số bước", "Cậu chạy sáu trăm bước về nhà mình", "Cậu chạy hai trăm bước về nhà mình")
after("D4", "như một cái bản lề khô đang đưa đi đưa lại.", " Từ rằm trước đến nay đã hơn ba mươi ngày. Nhưng chưa có tên thì ngày tháng cũng đi qua nó: với nó, mới là đêm thứ bảy.")
r("P13", "trong bốn năm ở Hà Nội cậu đã học được, cái việc duy nhất đáng giá mà bốn năm ấy", "trong ba năm ở Hà Nội cậu đã học được, cái việc duy nhất đáng giá mà ba năm ấy")
r("D3", "Một mạng làng là đúng số tên trong sổ. Không hơn, không kém.", "Sổ thiếu một tên thì lễ hụt, thừa một tên thì lễ hỏng. Ông nội viết thế, mẹ chép lại thế.")
r("6.3", "Lãm đến sân đình lúc canh ba,", "Lãm trở lại sân đình lúc gần canh năm,")
r("P6", "Cậu nhúng ngón trỏ vào cái vỏ ốc.\n\nVà cậu viết lên tấm vải đỏ hai cái tên.\n\nCái thứ nhất là tên cậu.\n\nCái thứ hai, cậu viết xong rồi cậu đứng lên, và cậu gọi nó to, ba lần,",
  "Cậu lấy cây bút của ông nội, nhúng vào cái vỏ ốc.\n\n\"Lần trước là tay tao bị cầm,\" cậu nói. \"Lần này tao viết.\"\n\nVà cậu viết lên tấm vải đỏ một cái tên. Tên cậu.\n\nTrăm trên trăm. Con gà trống thiến ngẩng cổ, gáy canh năm. Cửa hé.\n\nLúc ấy cậu mới bế đứa bé đứng lên, và cậu gọi một cái tên khác, to, ba lần,")
r("D2", "Trên đó có hai cái tên.\n\nMột mạng làng", "Trên đó có một cái tên. Trong sổ vừa có thêm một cái nữa. Trăm lẻ một.\n\nMột mạng làng")
r("P13", "Tháng Tám, cậu ra phố huyện", "Tháng Tám ta, cậu ra phố huyện")
after("M3", "ghi mấy chữ về một đợt dịch", ", vì ba đoàn người đã lên đây hỏi chuyện, và đoàn nào xuống đến ngã ba cũng quên mất mình lên hỏi ai")
after("M4", "nó trượt ra khỏi đầu họ như nước trượt khỏi lá khoai.", " Cậu gọi về ký túc xá. \"Hải à? Tao đây.\" Đầu dây bên kia im hai nhịp. \"Dạ... ai đấy ạ?\"")
r("6.7", '"Chú ơi, chú tên gì?"', '"Cậu ơi, cậu tên gì?"'); r("6.7", "mà bác Tí của nó", "mà cậu Tí của nó"); after("6.10", "Lãm vẫn đặt ra sân một bát cơm nguội.", " Nén hương cuối cùng trong cái hộp thì cậu đã thắp từ mùa đông đầu tiên, cho ông nội. Không ai khác thắp cho ông.")
r("bản đồ twist", "làng Đụn Rạ tập mười hai đêm", "làng Đụn Rạ tập cả tháng; tiếng người thì không phải chuột")
for x in bad: print("NOT FOUND", x)
# ---------- the name ----------
s = s.replace('chữ "L" của mẹ, chữ "L" mà bà viết', 'chữ "D" của mẹ, chữ "D" mà bà viết'); s = re.sub(r"\bLãm\b", "Dũng", s); s = re.sub(r"\bLÃM\b", "DŨNG", s)
head = f"""<!-- Made by docs/plot/make_v2.py from plot_draft.md; change that script, not this file. -->
> **Bản hai.** Bản thảo gốc giữ nguyên ở `plot_draft.md`. Bản này đổi tên nhân vật chính thành Dũng và vá {len(log)} chỗ theo `docs/2026-12-30-plot-check.md`. Danh sách chỗ sửa ở cuối.

"""
tail = "\n\n## Phụ lục: những chỗ đã sửa\n\nD = mục quyết định, P / M / số = mục trong bản kiểm tra.\n\n| Mục | Trước | Sau |\n|---|---|---|\n" + "\n".join("| %s | %s | %s |" % (w, *[(lambda t: (t[:90] + "…") if len(t) > 90 else t)(x.replace("\n", " ").replace("|", "/").strip()) for x in (a, b if not b.startswith(a) else "+ " + b[len(a):])]) for w, a, b in log)
(D/"plot_v2.md").write_text(head + s + tail + "\n", encoding="utf-8"); print(len(log), "changes")
