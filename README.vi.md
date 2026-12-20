# skillnest

[English](README.md) · **Tiếng Việt**

**Một "tổ" cho mọi skill của agent: nằm trong git repo của chính bạn, chia sẻ tới mọi máy và mọi coding agent.**

Bạn gom dần [skill](https://agentskills.io) (các thư mục có `SKILL.md`) cho Claude Code, Codex, Cursor, Gemini CLI… Rồi bạn có thêm một máy, hoặc dùng thêm một agent, thế là skill nằm lung tung mỗi nơi một kiểu. `skillnest` gom tất cả về một tổ duy nhất, là một git repo do bạn sở hữu, rồi link tổ đó vào thư mục skill của từng agent, trên từng máy. Push ở máy này, pull ở máy kia.

```text
                 ~/skills  (tổ của bạn: một git repo)  ⇄  GitHub  ⇄  các máy khác
                     │
      ┌──────────────┼───────────────┬──────────────────┐
~/.claude/skills  ~/.agents/skills  ~/.cursor/skills  ~/.gemini/skills ...
  Claude Code     Codex, Cline…     Cursor            Gemini CLI
```

- **Đồng bộ hai chiều.** `save` gom skill bạn vừa cài hoặc tự viết trên máy này rồi push lên. `sync` kéo chúng về ở các máy còn lại.
- **Mọi agent cùng lúc.** Có sẵn hơn 50 agent, agent nào đã cài trên máy sẽ được tự nhận ra.
- **Sửa tại chỗ.** Thư mục skill của agent *chính là* repo (qua symlink), nên sửa skill ở đó cũng là sửa trong git.
- **Không bao giờ mất dữ liệu.** Thứ gì đang chiếm chỗ sẽ được chuyển vào `~/.skillnest-backup/`, không bị xoá.
- **Chỉ cần bash + git.** Không cần Node, không chạy nền. Chạy được với bash 3.2 có sẵn trên macOS, và trên Linux.

Khác gì [`npx skills`](https://github.com/vercel-labs/skills)? Công cụ đó *cài* skill từ repo của người khác. `skillnest` *giữ bộ sưu tập của riêng bạn luôn đồng bộ* giữa các máy và các agent. Hai công cụ dùng chung rất hợp: cài bằng `npx skills add …`, sau đó chạy `skillnest save`.

## Cài đặt

```bash
curl -fsSL https://raw.githubusercontent.com/tungg-it/skillnest/main/install.sh | bash
```

Lệnh này clone công cụ vào `~/.local/share/skillnest` và tạo lệnh `~/.local/bin/skillnest`. Muốn cập nhật sau này thì chạy `skillnest self-update`.

Hoặc cài bằng npm (macOS / Linux):

```bash
npm install -g skillnest       # rồi: skillnest init
npx skillnest init             # hoặc chạy luôn không cần cài
```

## Bắt đầu nhanh

**Máy đầu tiên:** gom những skill bạn đang có thành một repo:

```bash
skillnest init                        # tạo ~/skills, import, link, commit
gh repo create my-skills --private --source ~/skills --push
```

**Các máy khác:**

```bash
skillnest clone https://github.com/<bạn>/my-skills
```

**Hằng ngày:**

```bash
skillnest save "thêm skill tdd"       # skill mới / vừa sửa → git
skillnest sync                        # git → máy này
skillnest status
```

## Các lệnh

| Lệnh | Làm gì |
|---|---|
| `init [dir]` | Tạo repo skill (mặc định `~/skills`) từ những skill đang có trên máy |
| `clone <url> [dir]` | Clone repo skill của bạn và link tất cả |
| `use <dir>` | Dùng một repo skill bạn đã có sẵn |
| `sync` | Pull, link skill mới, gỡ link của skill đã xoá, cài plugin còn thiếu |
| `save [message]` | Import skill mới trên máy, cập nhật `plugins.txt`, commit, pull, push |
| `status` | Từng thư mục: cái gì đã link, cái gì chỉ có trên máy này; trạng thái git |
| `agents` | Liệt kê các agent được hỗ trợ và agent nào đang được link |
| `agents set claude-code,codex` | Chỉ link vào các agent này (`agents auto` = mọi agent đã cài) |
| `link` / `unlink` | Tạo lại / gỡ toàn bộ link (skill vẫn nằm nguyên trong repo) |
| `add <dir>...` | Đưa một thư mục skill vào repo, thay bản đang có trong repo |
| `remove <name>...` | Bỏ một skill khỏi repo (vẫn giữ bản backup) |
| `plugins` | Cài các plugin Claude Code có trong `plugins.txt` |
| `self-update` | Cập nhật skillnest |

## Repo skill của bạn

```text
~/skills/
├── skills/          mỗi skill một thư mục, mỗi thư mục có SKILL.md
├── links.txt        skill nằm trong repo khác trên máy: chỉ link, không copy
├── ignore.txt       tên thư mục mà `save` không bao giờ import (vd. `synced` của Claude)
└── plugins.txt      plugin Claude Code, do `save` ghi ra và `sync` cài lại
```

`links.txt` tiện khi bạn phát triển một skill ngay trong project của nó:

```text
# <tên>       <đường dẫn>
my-tool       ~/code/my-tool/skill
```

Máy nào không có đường dẫn đó thì tự bỏ qua.

Hãy để repo ở chế độ **private** nếu nó chứa skill do người khác viết, vì nhiều skill không có giấy phép cho phép phân phối lại.

## Cách hoạt động

Với mỗi agent đã cài (thư mục home của nó tồn tại), mỗi `skills/<tên>` sẽ có một symlink tại `<thư mục skill của agent>/<tên>`. Nhiều agent đọc chung một thư mục (`~/.agents/skills`), nên thư mục đó chỉ được link một lần.

Khi ở chỗ cần đặt link đã có sẵn thứ gì đó:

- nội dung giống hệt → thay bằng link;
- nội dung khác → chuyển vào `~/.skillnest-backup/<thời-gian>/…` rồi mới link;
- `save` import những thư mục thật mà repo chưa có. Nếu repo đã có một bản khác, nó cảnh báo và giữ bản trong repo (dùng `add <dir>` để lấy bản trên máy).

Cấu hình nằm ở `~/.config/skillnest/config` (`repo=…`, `agents=auto|id,id`). Có thể ghi đè bằng biến môi trường: `SKILLNEST_REPO`, `SKILLNEST_TARGETS` (các thư mục cách nhau bằng dấu cách), `SKILLNEST_BACKUP`, `NO_COLOR`.

## Các agent được hỗ trợ

Hơn 50 agent, gồm Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode, Amp, Windsurf, Cline, Roo Code, Kilo Code, Droid, Goose, Warp, Zed, Kiro, Junie, Trae, Qwen Code… Xem bảng đầy đủ kèm thư mục skill của từng agent ở [README tiếng Anh](README.md#supported-agents).

Cách nhận diện và đường dẫn lấy từ [`agents.tsv`](agents.tsv). Thiếu agent hoặc đường dẫn đã đổi? Chỉ cần sửa một dòng, rất hoan nghênh PR.

## Đóng góp

```bash
test/run.sh                          # test end-to-end trong một $HOME tạm
shellcheck -S warning bin/skillnest install.sh test/run.sh
```

Để thêm một agent, thêm một dòng vào `agents.tsv` (phân cách bằng TAB: id, thư mục skill, đường dẫn nhận diện, tên hiển thị) và thêm vào bảng trong README.

Chưa hỗ trợ Windows (do symlink); dùng WSL thì được.

## Giấy phép

MIT
