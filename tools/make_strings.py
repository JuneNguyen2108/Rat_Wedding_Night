"""One-time generator for godot/i18n/strings.csv (keys,en,vi). After this the CSV itself is the source: edit it directly
(Excel / VS Code), Godot re-imports it. Placeholders: %s / %d (filled by code), {interact} etc. (replaced by key names).

    python tools/make_strings.py        # refuses to overwrite an existing CSV unless --force
"""
import csv
import os
import sys

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "i18n", "strings.csv")

S = [
    ("GAME_TITLE", "Đám cưới Làng Chuột", "Đám cưới Làng Chuột"),
    ("GAME_SUBTITLE", "Rat Village Wedding", "Đêm Tết, làng không người"),
    ("MENU_CONTINUE", "Continue", "Tiếp tục"),
    ("MENU_NEW_GAME", "New game", "Trò chơi mới"),
    ("MENU_CHAPTERS", "Chapters", "Chọn chương"),
    ("MENU_SETTINGS", "Settings", "Cài đặt"),
    ("MENU_CREDITS", "Credits", "Ghi công"),
    ("MENU_QUIT", "Quit", "Thoát"),
    ("BACK", "Back", "Quay lại"),
    ("YES", "Yes", "Có"),
    ("NO", "No", "Không"),
    ("DIFF_TITLE", "How dangerous is the night?", "Đêm nay nguy hiểm đến đâu?"),
    ("DIFF_EASY", "Easy", "Dễ"),
    ("DIFF_MEDIUM", "Medium", "Vừa"),
    ("DIFF_HARD", "Hard", "Khó"),
    ("DIFF_HELL", "Hell", "Địa ngục"),
    ("DIFF_EASY_DESC", "Slower cats, more help on screen, many checkpoints.", "Mèo chậm hơn, nhiều trợ giúp, nhiều điểm lưu."),
    ("DIFF_MEDIUM_DESC", "The night as it was meant to be.", "Đêm đúng như vốn dĩ của nó."),
    ("DIFF_HARD_DESC", "Sharper cats, more traps, one checkpoint per area, little help.", "Mèo tinh hơn, nhiều bẫy hơn, mỗi khu một điểm lưu, ít trợ giúp."),
    ("DIFF_HELL_DESC", "Every night is a Blood Moon. One swipe kills. No healing. Saves only at the start of a chapter.", "Đêm nào cũng là Trăng Máu. Một cú vồ là chết. Không hồi máu. Chỉ lưu khi bắt đầu chương."),
    ("DIFF_HELL_LOCKED", "Finish a chapter on Hard to unlock.", "Hoàn thành một chương ở mức Khó để mở khóa."),
    ("CONFIRM_OVERWRITE", "There is already a save on this difficulty. Start over?", "Đã có bản lưu ở mức này. Chơi lại từ đầu?"),
    ("CHAPTER_N", "Chapter %d", "Chương %d"),
    ("CH_LOCKED", "Locked", "Chưa mở"),
    ("CH_COMING", "Coming later", "Sắp ra mắt"),
    ("CH1_TITLE", "The Betrothal", "Lời hứa hôn"),
    ("CH1_OBJ", "Cross the dead village to the communal house (đình).", "Băng qua làng chết, đến sân đình."),
    ("CH2_TITLE", "The Rooster", "Con gà trống"),
    ("CH2_OBJ", "Take the boiled chicken from the Lý family altar.", "Lấy con gà luộc trên bàn thờ nhà họ Lý."),
    ("CH3_TITLE", "The Fish", "Con cá"),
    ("CH3_OBJ", "Take a fish from the flooded rice field.", "Bắt một con cá ở cánh đồng ngập nước."),
    ("CH4_TITLE", "Betel and Wine", "Trầu và rượu"),
    ("CH4_OBJ", "Gather betel and wine.", "Tìm trầu và rượu."),
    ("CH5_TITLE", "Betrayal", "Phản bội"),
    ("CH5_OBJ", "Sabotage the wedding.", "Phá đám cưới."),
    ("CH6_TITLE", "The Wedding Night", "Đêm cưới"),
    ("CH6_OBJ", "Face Ông Mèo.", "Đối mặt với Ông Mèo."),
    ("PRESS_ANY_KEY", "Press any key", "Nhấn phím bất kỳ"),
    ("PLACEHOLDER_LEVEL", "(Test course for now: the real map arrives in milestone M4 / M5.)", "(Tạm thời là đường thử: bản đồ thật sẽ có ở mốc M4 / M5.)"),
    ("PAUSE_TITLE", "Paused", "Tạm dừng"),
    ("RESUME", "Resume", "Tiếp tục"),
    ("MAP", "Map", "Bản đồ"),
    ("NOTES", "Notes", "Ghi chép"),
    ("RESTART_CP", "Restart from checkpoint", "Chơi lại từ điểm lưu"),
    ("MAIN_MENU", "Main menu", "Về menu chính"),
    ("MAP_SOON", "The paper map fills in as you explore. It arrives with the connected village (milestone M4).", "Bản đồ giấy sẽ hiện dần khi bạn khám phá. Sẽ có cùng ngôi làng liền mạch (mốc M4)."),
    ("NOTES_EMPTY", "No notes found yet.", "Chưa tìm thấy ghi chép nào."),
    ("CAUGHT", "Caught", "Bị bắt"),
    ("DIED_FALL", "You fell from too high.", "Bạn ngã từ quá cao."),
    ("DIED_DROWN", "You drowned.", "Bạn bị chết đuối."),
    ("DIED_HIT", "The cat got you.", "Con mèo đã vồ được bạn."),
    ("RETRY", "Retry", "Thử lại"),
    ("DAWN", "Dawn", "Bình minh"),
    ("NEXT_CHAPTER", "Next chapter", "Chương tiếp theo"),
    ("SET_GRAPHICS", "Graphics", "Đồ họa"),
    ("SET_CONTROLS", "Controls", "Điều khiển"),
    ("SET_AUDIO", "Audio", "Âm thanh"),
    ("SET_ACCESS", "Accessibility", "Trợ năng"),
    ("SET_LANGUAGE", "Language", "Ngôn ngữ"),
    ("SET_GAME", "Game", "Trò chơi"),
    ("SET_PRESET", "Quality", "Chất lượng"),
    ("PRESET_LOW", "Low", "Thấp"),
    ("PRESET_MEDIUM", "Medium", "Vừa"),
    ("PRESET_HIGH", "High", "Cao"),
    ("PRESET_ULTRA", "Ultra", "Rất cao"),
    ("SET_FOV", "Field of view", "Góc nhìn"),
    ("SET_BRIGHTNESS", "Brightness", "Độ sáng"),
    ("SET_GRAIN", "Film grain", "Hạt phim"),
    ("SET_VSYNC", "V-Sync", "Đồng bộ dọc (V-Sync)"),
    ("SET_FULLSCREEN", "Fullscreen", "Toàn màn hình"),
    ("SET_MAXFPS", "Frame limit", "Giới hạn khung hình"),
    ("UNLIMITED", "Unlimited", "Không giới hạn"),
    ("SET_SENS", "Mouse sensitivity", "Độ nhạy chuột"),
    ("SET_INVERT", "Invert Y", "Đảo trục Y"),
    ("SET_CROUCH_TOGGLE", "Crouch: toggle instead of hold", "Cúi: bấm một lần thay vì giữ"),
    ("SET_KEYS", "Keys", "Phím"),
    ("PRESS_KEY", "Press a key…", "Nhấn một phím…"),
    ("RESET", "Reset", "Đặt lại"),
    ("ACT_move_forward", "Forward", "Tiến"),
    ("ACT_move_back", "Back", "Lùi"),
    ("ACT_move_left", "Left", "Trái"),
    ("ACT_move_right", "Right", "Phải"),
    ("ACT_sprint", "Sprint", "Chạy nhanh"),
    ("ACT_crouch", "Crouch", "Cúi"),
    ("ACT_jump", "Jump / climb (hold)", "Nhảy / leo (giữ)"),
    ("ACT_interact", "Interact / drag (hold)", "Tương tác / kéo (giữ)"),
    ("ACT_lantern", "Lantern", "Đèn lồng"),
    ("ACT_map", "Map", "Bản đồ"),
    ("ACT_journal", "Notes", "Ghi chép"),
    ("SET_MASTER", "Master", "Tổng"),
    ("SET_MUSIC", "Music", "Nhạc"),
    ("SET_SFX", "Effects", "Hiệu ứng"),
    ("SET_AMBIENCE", "Ambience", "Âm thanh môi trường"),
    ("SET_VOICE", "Voice", "Lồng tiếng"),
    ("SET_SUBTITLES", "Subtitles", "Phụ đề"),
    ("SET_SUB_SIZE", "Subtitle size", "Cỡ phụ đề"),
    ("SET_REDUCE_FLASH", "Reduce flashes (lightning)", "Giảm chớp sáng (sét)"),
    ("SET_COLORBLIND", "Colour-blind safe alerts", "Cảnh báo dễ nhìn cho người mù màu"),
    ("SET_SHAKE", "Camera shake", "Rung máy quay"),
    ("SET_BLOOD", "Blood Moon red tint", "Độ đỏ của Trăng Máu"),
    ("SET_DIFFICULTY", "Difficulty", "Độ khó"),
    ("DIFF_ONLY_LOWER", "You can lower the difficulty any time; raise it only at the start of a chapter.", "Bạn có thể giảm độ khó bất cứ lúc nào; chỉ tăng được khi bắt đầu chương."),
    ("BENCH_TITLE", "Tuning the graphics for your computer…", "Đang chỉnh đồ họa cho máy của bạn…"),
    ("BENCH_DONE", "Quality set to %s. You can change it in Settings.", "Đã chọn chất lượng %s. Bạn có thể đổi trong Cài đặt."),
    ("FAREWELL", "See you again", "Hẹn gặp lại"),
    ("CREDITS_BODY", "A game by Albert.\n\nInspired by the Đông Hồ folk print \"Đám cưới chuột\" (The Rats' Wedding).\n\nTextures, skies and models: Poly Haven (CC0). Engine: Godot 4 (MIT). Terrain3D, LimboAI, ProtonScatter (MIT).\nFull list: docs/ASSETS.md", "Trò chơi của Albert.\n\nLấy cảm hứng từ tranh Đông Hồ \"Đám cưới chuột\".\n\nVân bề mặt, bầu trời và mô hình: Poly Haven (CC0). Engine: Godot 4 (MIT). Terrain3D, LimboAI, ProtonScatter (MIT).\nDanh sách đầy đủ: docs/ASSETS.md"),
    ("PROMPT_PICK_UP", "[{interact}] Pick up", "[{interact}] Nhặt"),
    ("PROMPT_DROP", "[{interact}] Put down", "[{interact}] Đặt xuống"),
    ("PROMPT_DRAG", "Hold [{interact}] to drag", "Giữ [{interact}] để kéo"),
    ("PROMPT_DRAGGING", "Dragging…", "Đang kéo…"),
    ("PROMPT_READ", "[{interact}] Read", "[{interact}] Đọc"),
    ("HUD_HIDDEN", "Hidden", "Đang ẩn"),
    ("HUD_SAVED", "Saved", "Đã lưu"),
    ("HUD_EXHAUSTED", "Out of breath", "Hết hơi"),
    ("NOTE_COURSE_TITLE", "A torn page", "Trang giấy rách"),
    ("NOTE_COURSE_BODY", "...the first night the cats came, the lamps went out one by one. By the third night nobody lit them any more...", "...đêm đầu tiên lũ mèo kéo đến, những ngọn đèn lần lượt tắt. Đến đêm thứ ba thì chẳng còn ai thắp đèn nữa..."),
    ("CLOSE", "Close", "Đóng"),
    ("COURSE_HELP", "Test course: R = last checkpoint · K = hurt 25", "Đường thử: R = điểm lưu gần nhất · K = mất 25 máu"),
]


def main():
    if os.path.exists(OUT) and "--force" not in sys.argv:
        print("exists, not overwriting:", OUT)
        return
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["keys", "en", "vi"])
        w.writerows(S)
    print(len(S), "strings ->", OUT)


if __name__ == "__main__":
    main()
