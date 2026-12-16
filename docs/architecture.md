# Agent Workflow Terminal 設計書

> 文書ステータス: 会話で確定した仕様の整理 + 未確定事項の明示
>
> 作成日: 2026-08-31
>
> 最終更新: 2026-12-16(ユーザーの決定で、⌘Spaceで隠してから出したときに、隠す前の状態(ほかのアプリの裏にあったウィンドウを含む)にすべて戻ることを受け入れると§5.4、§5.5に確定した。隠し方(`NSApp.hide`)は変えず、前面のウィンドウだけを`orderOut`する案は採らない。「最後に使ったウィンドウを出す」は、隠していない状態から出すときの話である(Issue #1041)。以下はそれ以前の履歴。2026-12-08: ユーザーの決定で、Projectを単位に別のウィンドウへ切り出し、既存のウィンドウへ結合できるようにすると§5.5に確定し、「メインwindowは1枚」を改めた。Projectは常にちょうど1つのウィンドウに属し、各ウィンドウのOverviewにはそのウィンドウのProjectだけを出す(§13)。ウィンドウを閉じたら中のProjectは残りのうち最後に使ったウィンドウへ戻し、分け方と位置は再起動後も復元する。項目の名前、ショートカット・⌘Space・通知の対象などの細部は、現在の推奨として§5.4、§5.5、§11.2、§16.1に書いた(Issue #1030・#1032)。同日、実装に合わせて、閉じたウィンドウのProjectの戻し先を到達できるProjectのあるウィンドウから選ぶこと、切り出したウィンドウの位置と大きさ、端末のタイトルをウィンドウの名前に使わないことを、現在の推奨として§5.5に書き足した(Issue #1032)。以下はそれ以前の履歴。2026-11-20: ユーザーの決定で、Viewer Drawer(Code／Diff)とCloseの確認(セッションを閉じる確認を含む)は、開いたセッションのディレクトリ(Project Rootかworktree)だけを対象にし、同じProjectのほかのworktreeのセッションへ切り替えている間は出さないと§3.1、§3.4、§6.1に確定した。Drawerの状態を同じディレクトリの複数のセッションで共有すること、⌘⇧C／⌘⇧Dとメニューが表示中のセッションのディレクトリのDrawerだけを開閉すること、並びと幅を全体で共通にすること、確認は隠すだけで破棄せず戻れば同じ段階で出すこと、対象のworktreeのセッションがもう無いときは表示中のセッションによらずCloseの確認を出すこと、Overviewで表示中でないセッションを閉じるときはそのセッションへ表示を切り替えてから確認を出すことは、現在の推奨として§3.4、§6.1、§13に書いた(Issue #1027)。以下はそれ以前の履歴。2026-11-16: ユーザーの決定で、Overviewの表示中の印を、表示中のセッションの見出しの下の最初の行ではなく、tmuxでフォーカスのあるpane(`pane_active`かつ`window_active`)の行に付けると§13に確定した。印はフォーカスの所在を表し、Overviewの行を押してpaneへ移ったときも端末の中でpaneを移ったときも観測で追従する。フォーカスのあるpaneに行が無いときとまだ観測できていないときはどの行にも印を付けないこと、行を押してpaneを選べたら次の観測を待たずに印を移すことは、現在の推奨として§13に書いた(Issue #1025)。以下はそれ以前の履歴。2026-11-13: ユーザーの決定で、detached HEADのworktreeのCloseを、選択肢1〜4のすべてを拒否する扱いから、3と4だけを拒否して1と2を選べる扱いに改めると§3.4に確定した。拒否の案内は作業途中の状態の有無で分け、detachedなだけのときは`git switch -c <名前>`とHEADを含むremote branchを示す。3を条件付きで許す案は保留として§25に置いた。同日、ユーザーの決定で、OverviewのProjectの順を「登録順に固定」から「ユーザーが並べ替えた順」に改めると§13に確定した。並べ替えは設定画面(⌘,)のProjectタブだけで行い、Overviewには並べ替えの操作を置かない。Projectタブの登録済みProjectの一覧は「Project」1つにまとめ、各行に名前を伏せるチェックを置いて同じ一覧で並べ替える。この順を⌃Tab／⌃⇧Tabと⌘↑／⌘↓の移動(§5.4)にも使い、§16.1の保存先に保ち、ClientはHostの順に従う(§20.3)。並べ替えのUIの形は現在の推奨として実装で選ぶ。同日、実装に合わせて、並べ替えの操作をProjectタブの一覧の各行の上へ・下へのボタンとすると、現在の推奨として§13に書き足した(Issue #1020)。以下はそれ以前の履歴。2026-11-12: ユーザーの決定で、Project名を伏せる設定をメニューから設定画面(⌘,)のProjectタブのチェックへ移すと§13に確定した。メニューは廃止し、ショートカットは引き続き割り当てない。Projectタブでの並べ方は現在の推奨として§13に書いた(Issue #1016)。同日、EvidenceのViewerと⌘⇧Eが今のアプリに無いことを§5.4、§14に書き足した。Evidenceの設計は残す(Issue #1009)。同日、ユーザーの決定で、Projectごとに名前を伏せて表示できるようにすると§13に確定した。設定はメニューのチェックリストだけで行い、伏せた名前は1文字目と伏字にする。伏字の数、メニューの位置、伏せる箇所は現在の推奨として§13に書いた(Issue #1001)。同日、ユーザーの要望で、表示中のセッションと同じディレクトリ(Project RootのセッションならProject Root、worktreeのセッションならそのworktree)にAgentも起動する新規セッションを開くショートカットを⌘⇧Nとすると§3.1、§5.4に確定した。Agentを起動しない新規セッションのショートカットは今は置かない(Issue #1002)。同日、ユーザーの決定で、表示中のセッションのProjectをOverviewで閉じる・開くショートカットを既定⌘←／⌘→で足すと§5.4、§13に確定した。⌘←／⌘→は端末と入力欄の行頭・行末への移動と重なるが、それを受け入れる(Issue #1000)。同日、先頭8 KiBにNULバイトを含まずUTF-8で復号できないファイルをバイナリと区別し、`Open anyway`の確認を経て不正なバイトをU+FFFDに置き換えて表示すると、現在の推奨として§7.2、§7.3に書き足した。過去版も同じ扱いにした(Issue #247)。同日、実装に合わせて、Diffの分岐元の「一致」の判定(解決した完全名と正準等価で比べ、refの一覧にUTF-8のバイト列で在る候補の綴りを採る)を、現在の推奨として§9.1.1に書き足した。`core.precomposeunicode=false`でrefがNFD・記録がNFCの組も分岐元が無いものとする(Issue #842・#895)。以下はそれ以前の履歴。2026-11-11: ユーザーの決定で、次を確定した。Diffの分岐元は、今のbranchと同名のremote-tracking ref(すべてのremote)を採らず、作成後の`branch: Reset to <ref>`を作成時の記録より優先する。同名の別の名前空間のrefを採りうる場合と`rebase --onto`は限界として残す(§9.1.1、Issue #838・#841・#900)。SessionStart hookは、アプリに登録されたProjectかを`hostctl`の読み取り専用の問い合わせで確かめてから知らせる(§3.1、Issue #819)。問い合わせの形(`hostctl project check`)と、確かめられないときは知らせないことは現在の推奨として§3.1、§21.4に書いた。iOS／iPadOSのSSHはCitadelを使わずSwiftNIO SSHを直接使い、iPadのアプリは`iOS/`に置く(§20.6、Issue #806)。iPadの日本語の入力欄の送る時点、出し方、Esc・Ctrl・矢印の扱いを決めた(§20.6、Issue #807)。同日、Overviewのマージ済みの印の判定で、一度マージ済みと判定したbranch先端の答えを既定branchが進んでも使い回すことと、GitHubにアクセスせずローカルのrefだけを読むことを§3.4に確定し、印の形と判定の細部を現在の推奨として§3.4、§5.3、§13に書き足した(Issue #879)。同日、worktreeへ引き渡すときにIssueの概要(タイトル)を渡し、アプリが新しく作ったセッションのpaneの`@awt_purpose`に書くと確定し、§12.7の「目的はアプリだけが書く手入力」を改めた。渡し方(`hostctl worktree open`の`--purpose`)、検査、失敗時の扱いは現在の推奨として§3.1、§21.4に書き足した(Issue #837)。同日、ユーザーの要望で、Diffを開いたら表示中のsnapshotが無ければすぐに作って表示し、種類や比較先を選び直したときも作り直すと§9.3に書き足した。同日、ユーザーの決定で、§9.3の履歴メニューと§9.4のReview状態(`Reviewing`／`Reviewed`)を廃止し、§9.4を削除して付録Aに足した。過去のsnapshotは未送信コメントのバナーから開き、最新へ戻る操作で戻ることを現在の推奨とした(Issue #830)。同日、Diffの比較元の既定を、upstreamから分岐元(branchのreflogの最古の`branch: Created from <ref>`)へ変えると§9.1.1に確定した(Issue #829)。同日、Project RootのセッションのAgentが`hostctl worktree open`でworktreeのセッションへ作業を渡した後、Overviewのそのpaneの行を「引き渡し済み」の印で示すと、§3.1、§5.3、§13、§21.4に現在の推奨として書き足した(Issue #828)。同日、OverviewのProjectの見出しを、開閉の印だけでなく行のどこを押しても開閉するようにすると、§13に現在の推奨として書き足した(Issue #826)。同日、OverviewのProjectの見出しの開閉の印を常に出し、worktreeのセッションの表示中の印を見出しではなく見出しの下の最初の行に付けると、§13に現在の推奨として書き足した(Issue #822)。同日、実装に合わせて、Skill PluginがProject RootのセッションでSkillを使うよう促すSessionStart hookを持つことを§3.1に書き足した(Issue #817)。以下はそれ以前の履歴。2026-11-10: Overviewの見出しの右クリックの新規セッションを、シェルだけを立ち上げる通常の項目と、Projectの起動コマンドでAgentも起動する項目の2つにした。「人の操作で開くセッションではAgentを起動しない」を改めた(§3.1、§13、Issue #805)。以下はそれ以前の履歴。モバイルクライアントの検討を作り直し、作業PCより先にiPadを優先して作る順序、OSごとのネイティブ実装、SSHでの接続、CodeとDiffの提供、無料の署名を確定した(§20.1、§20.4〜§20.8)。以下はそれ以前の履歴。セッション移動をProjectをまたいで行うようにした(§5.4)。セッション移動の既定のショートカットを⌘↑／⌘↓に変更した(§5.4)。⌘Spaceの切り替えと表示先を確定した(§5.4)。Gate 3の記録に写っていない画面の信号の採用条件を確定した(§12.5)。実装に合わせて§3.4、§3.5、§12.5、§12.7、§13、§21.4の記述を補った。Closeのbranchを決められないstashの扱いを確定した(§3.4)。ツールバーのProjectメニューの廃止、⌘を伴わない割り当ての禁止、Codexの更新の確認のPermission化、導入順序を確定した(§5.4、§12.8、§20.8)。以下はそれ以前の履歴。Agentが公開したbranch名の表示と、Agentが作業中のworktreeを対象とする決定を取り下げた(§5.3)。以下はそれ以前の履歴。Project RootのAgentは実装の指示を受けたらworktreeを作り、`hostctl worktree open`で作らせたworktreeのセッションへ作業を渡して自分は終えると確定した(§3.1)。Agentへの手順はClaude CodeのSkill Pluginで知らせ、Agentの起動コマンドはProjectごとにアプリで設定して`hostctl`の応答で返す。アプリはAgentを起動しない。以下はそれ以前の履歴。Agentがステータスラインから作業ディレクトリとbranchを公開し、Overviewのセッションの行にbranch名を出すと確定した。Code／Diff／EvidenceとDiffコメントはAgentが作業中のworktreeを対象とする。Project Rootという見出しは出さない。以下はそれ以前の履歴。#672: タブ列をなくし、呼称をセッションに統一した。Overviewは既定で表示するメインwindowの左サイドバーだけとし、切り替えと見出しの右クリック操作を集約する。Project内は開いた順に固定し、要対応は印と件数で示す。branch名の表示をやめてAgentの作業ディレクトリ名を出すことにし、全セッションの作業概要の右クリック一覧を廃止した。以下はそれ以前の履歴。Task Tabの名前を、そのタブで今作業しているbranch名にすると§5.3に確定した。同じ日の「worktree名で固定する」を置き換え、同名のタブの`_1`／`_2`と、長い名前の省略を定めた。同日、Claude Codeのタブ操作を確定した。Claude CodeはこのアプリのMCPまたはAPIでタブを作れるが、新規タブはユーザーが命令したときだけ開く(§3.1)。新規出現したworktreeは自動でActiveにせずInactiveから始め、Active化は人が選ぶ(§3.2・§3.3)。`+ New Task`で開いたタブは、Agentがworktreeを作ってディレクトリを移してもsessionは移動せず、Project Rootのタブのまま残す(§3.1。§25の未確定事項を解消)。同日、キーボードショートカットの既定と変更を§5.4に確定した。Project移動を⌘⌥↑／⌘⌥↓、タブ移動を⌘⌥←／⌘⌥→、Overview・Code・Diff・Evidenceの開閉を⌘⇧O・⌘⇧C・⌘⇧D・⌘⇧Eとし、割り当てを設定画面で変えられるようにし、⌘Spaceでどのアプリからでもこのアプリを前面に出す。§6.1にViewerを開閉するショートカットの動きを、§13に⌘⇧Oでウィンドウ表示のOverviewも閉じることを確定した。同日、正式プロダクト名をAgent Workflow Terminalに確定し、名前のWorkflowの意味を§0に、Part IIの呼び方をAgent Skillsに揃えた。同日、リモート利用の構成を作り直した(§20)。HostをメインPC(Mac Studio)のこのアプリ、Clientを作業PC(MacBook Pro)とiPhone・iPad・Androidとし、Tailscale上のSSHまたはMoshで接続すること、ClientでProjectとタブまで再現すること、Clientでセッション一覧・Diffの確認・Diffへのコメントができることを確定した。Androidが加わったため、CloudKitによる通知中継と接続先の同期、Apple IDでのpairing、「通知を先、遠隔操作を後」の導入順序とモバイル初版の利用条件を取り消した。2026-11-06: 実装に合わせて次を書き足した。§3.4: Closeの安全確認は`refs/replace/`と`info/grafts`を無視して読む。§9.3: 別のsnapshotに残る未送信コメントの通知。§12.3: 長時間`Unknown`の通知の既定を§11.2と揃えた。2026-11-05: §3.4に、lockされたworktreeとsubmoduleを含むworktreeではCloseの3と4を拒否し、1と2だけを選べると確定した。2026-11-04: §12.7の連携変数と目的の書き込み、目的欄の既定の表示に使うtitleで、見えない文字(default-ignorableと空白)だけの値を未設定と同じに扱うと書き足した。§12.7に、目的が未入力のpaneでtitleを既定の表示にする規則を、titleが状態表示になるCodexのpaneにもそのまま当てはめ、Adapterで見分けて隠さないと確定した。2026-11-03: §4.3のtmux実行ファイルのパスの上書きを、設定画面の入力欄とUserDefaultsで与え、次の起動から反映し、使えない上書きでは既定の探索場所へ落ちないと確定した。§4.4に、アプリ側の`scrollback-limit`の製品既定をコードから与え、このアプリ用の設定ファイルで上書きできると確定した。§3.3のResume時の設定修復に、`window-size`の未設定の判定方法(tmux 3.8で計測)と、修復の対象をcurrent windowにすることを確定した。§4.4に、アプリ側の`scrollback-limit`の製品既定をコードから与え、このアプリ用の設定ファイルで上書きできると確定した。§9.1.3の`--ignore-submodules=untracked`を`git status`にも明示すること、それが`git status`の既定ではなく`git diff`に揃える選択であること、Close時の確認とFile Browserは`none`のままであることを書き足した。§4.4に、アプリ側の`scrollback-limit`の製品既定をコードから与え、このアプリ用の設定ファイルで上書きできると確定した。§3.3のResume時の設定修復に、`window-size`の未設定の判定方法(tmux 3.8で計測)と、修復の対象をcurrent windowにすることを確定した。§4.4に、アプリ側の`scrollback-limit`の製品既定をコードから与え、このアプリ用の設定ファイルで上書きできると確定した。Overviewの目的が未入力のpaneでは、tmuxのpaneのtitleを目的欄の既定の表示にする(書き込みはしない)と§12.7と§13に確定した。OverviewのProjectの見出しを開閉でき、閉じたProjectのNeeds Attentionは見出しに件数で示し、開閉の状態を再起動後も引き継ぐと§13に確定した。同日、実装に合わせて3つの例外を確定した。§5.4にタスクタブを切り替える⌃Tab／⌃⇧Tabを、§3.3のResume時の設定修復に`detach-on-destroy`を無条件に入れ直すことを、§16.1の「削除して解除」に保存データを読めなかったときはアプリ内データを残すことを書き足した。2026-11-02: §12.2と§12.6の`Ready for Review`の先出しの許容値を、最小変化行数2を入れた今の製品の採点(443中4.7%、recall 0.953)に直すと確定した。Overviewの表示形態を、独立したウィンドウとメインwindowの左サイドバーから選べるようにし、選んだ形態を再起動後も引き継ぐと§13に確定した。画面の変化の履歴をAgentのプロセスごとに持つことを§12.4.2に確定した。開発中のUI確認の起動だけは専用socketのtmux serverを使う例外を§4.1に確定した。§11.2のローカル通知に、別のタブへ移ったpaneの状態の引き継ぎと、基準の時点のまとめの例外を書き足した。`Inactive`メニューで選んだActive化と、自動でActiveになった新しいworktreeでは、確認なしにsessionを作ると確定した。起動時の復元でsessionが消えていたタブは選んでも黙って作らず、再接続の操作を出すと確定した。停止中に消えたworktreeは起動後のスキャンでも見つからなければ消失として落とすことと、§19.2の候補の表示をMainの選択で満たすことを確定した。タブの右クリックの作業概要一覧の、1つのタブにAgent paneが複数あるときの表し方の推奨を足した。Macのローカル通知の基準・抑止をタブ単位に読み替えた。2026-11-01: Viewer Drawerの表示方法を並べて表示だけにし、Code／Diffの中身の並びを左右か上下から選べるようにした。1つのworktreeとProject Rootに複数のタブを開けるようにし、タブごとに独立したtmux sessionを持たせた。同日に決めた`+ New Task`のwindow追加はこれで置き換えた。タブの右クリックから全タブの作業概要を一覧する。2026-10-09〜10-31の実装に伴う決定 — Overview window、Diffの比較元・範囲の明示、Code Viewerの履歴・blame、Macのローカル通知、Projectの登録解除時のsession・データ削除、Drawerの1ペイン化、`+ New Task`の入口 — を反映)
>
> 以前の更新: 2026-10-08(未確定事項の一括決定。Diffの表示先をDrawerへ一本化、Closeの拒否条件と`-D`、Resume時の設定修復、pane概要の連携形式・優先順位・寿命、通知の重複抑止などを反映。同日の追加決定で、Overviewの形態と概要の入力箇所、状態表示とショートカットの原則、判断待ち検出の偏り、通知中継のCloudKit化とpairing、iOSの配布経路、libghosttyの版数固定、対応OSと保存先path、質問fallbackの受け取り方、モバイルの接続鍵・接続先の同期・VPNの例を反映)
>
> 参照会話: `AI開発フロー整理` (`6a9211a1-6a4c-83ec-9903-b3514cd9c595`)
>
> 開発名称: `agent_workflow_terminal`
>
> 正式プロダクト名: Agent Workflow Terminal(確定 2026-11-08。略称AWT。§0、§23.3)

## 0. この文書の読み方

この文書は、参照会話で検討した内容を次の4区分に分けて記録する。

| 表記 | 意味 |
|---|---|
| **確定** | ユーザー回答によって採用が明示された仕様、または後続の会話で明確に上書きされた最終仕様 |
| **現在の推奨** | 技術検討上の第一候補。実装決定ではなく、PoCに合格した場合の採用候補 |
| **未確定** | 会話で提案されたが、ユーザーによる採用確定がない内容、または詳細が未定の内容 |
| **対象外／不採用** | 実装しないこと、または後続の決定で撤回されたことが明確な内容 |

特に、次の2領域を混在させない。

- **Part I: Terminalアプリ本体** — Project、worktree、tmux、Viewer、状態検出、リモート接続(作業PC・モバイル)、ローカル保存など。
- **Part II: Agent Skills** — 要件定義、設計、実装、検証、成果物による引き継ぎなど。

TerminalはAgent Skillsが進める開発の表示・操作・レビューを支援するが、Agent Skillsのオーケストレーターそのものにはしない。

**製品名のWorkflowが指すもの — 確定(2026-11-08)。** 正式プロダクト名はAgent Workflow Terminalとする。名前のWorkflowは、人が複数のAgentに仕事を任せ、その状態を見て、Diffをレビューし、コメントを返すという作業の流れ(Part I)を指す。Part IIのAgent Skillsのphase構成(§28)の名前ではなく、TerminalがそのphaseをAgentに代わって進めることも意味しない。この文書ではPart IIの対象を「Agent Skills」と呼び、「開発フロー」「workflow」とは呼ばない。リポジトリ自身の開発の進め方(`CLAUDE.md`の「Development pipeline」)もこの名前とは別物である。

---

# Part I. Terminalアプリ本体

## 1. プロダクト思想

### 1.1 確定した中核思想

本プロダクトは、単なるターミナルエミュレーターでも、AI専用IDEでも、Agentダッシュボードでもない。

> **Mac/PCを実行母艦として複数のAI Agentをworktree単位で並行稼働させ、人間がAgent Terminalを中心に、必要なときだけコード・Diff・Evidenceを確認し、どこからでも介入できるTerminalアプリ**

確定した設計原則は次のとおり。

1. **1開発Task = 1 worktree**とし、1つのworktreeには1つ以上のセッションを開ける(§3.1、2026-11-01)。
2. セッションはtmux sessionと1:1で対応する。
3. UIの主役は常に**Agent Terminal**とする。
4. Code、Diff、Evidenceは必要時だけViewer Drawerで開く。別窓では開かない(§1.2)。
5. tmuxのpane構造と操作体系を活用し、独自のTerminal pane managerを再実装しない。
6. Claude Code専用アプリにはせず、Agent Adapterで複数Agentを扱う。
7. Gitの閲覧機能は強くするが、Git変更操作はAgentまたは通常Terminalに任せる。
8. メインPC(Mac)を唯一の実行ホストとし、作業PCとモバイル(iPhone、iPad、Android)にはrepositoryやAgent実行環境を置かない(§20)。
9. Terminal本体とAgent Skillsを疎結合に保つ。
10. 復元・履歴・Evidenceは、worktreeがなくなった後も必要に応じて参照できるようにする。
11. **単一ユーザー**を前提とする。1人の開発者が自分のMac/PC hostと自分のデバイス群で利用する。

### 1.2 利用目的と優先順位 — 確定(2026-09-07)

第一の目的は、並行稼働するAgentセッションで何をしていたかを思い出す時間を減らすこと。
第二の目的は、人間の判断待ちを見落とさないこと。想定規模は3プロジェクト、各2〜3タスクで、
1タスク内の別paneにClaude CodeとCodexを含む複数Agentが動く。Agent内部のsubagent一覧は対象に含めない。

人間は要件・設計を質問に答えながら対話で確認し、PRレビューを行う。フェーズ進行とガードレールは
プロジェクト側ハーネスの責務であり、Terminalは目的・現在地・観測状態を表示する。
概要は「ログイン不具合を修正する｜設計相談中」程度とし、判断待ち・作業中・終了等は別のアイコンで表す。
全プロジェクト・全タスクのAgent paneを、タスクを切り替えずに一覧で確認できることを中核要件とする(§13)。
ユーザーがウィンドウを分けている間は、各ウィンドウの一覧がそのウィンドウのプロジェクトに限られることを受け入れる(2026-12-08、§5.5)。

Diffは対象タスクと比較元を指定して閲覧できるようにする。**表示先はViewer Drawerとし、別窓
(組み込み別窓・外部ツール連携とも)は設けない — 確定(2026-10-08)。** 2026-09-07に記録した
「別窓で閲覧したい」は撤回し、比較元の指定はDrawerの中で実現する。Code・Evidenceも同じくDrawerで開く(§6)。
この決定はアプリ内での閲覧先についてのものであり、Code ViewerとDiffに出ている`.html`／`.md`ファイルを
OSの既定アプリへ渡す導線(§7.3)はこれを覆さない — 確定(2026-11-01)。URLをOSの外部ブラウザで開く
(§6.2、§18)のと同じ扱いである。
Gitツリー表示は追加候補であり必須ではない。編集はviや外部IDEで行う。

### 1.3 明示的に作らないもの

- 高機能なコードエディタ／IDE
- フル機能のGitクライアント
- GitHub PRレビュークライアント
- CIダッシュボード
- tmuxの完全GUI置換
- Chrome DevTools相当のWeb Preview
- リモートデスクトップ／VNC機能
- Claude Code出力を解析して再構成する独自Chat UI
- 独自Remote Terminal protocol
- Git認証情報、SSH鍵、アクセストークンの管理機能(モバイルクライアントがHostへ接続するための鍵を機器内で1つ生成・保持することは除く。§20.6)
- マルチユーザー／チーム共有機能(アカウント、権限管理、複数人での同一Host共有)
- 独自のリレーサーバやNAT越えインフラ(到達性は既存VPNへ委譲する)

## 2. 概念モデル

### 2.1 確定モデル

```text
Application
└─ Projects
   └─ Project
      ├─ Main / Project Root
      │  └─ セッション (tmux sessionと1:1。最低1つは常設)
      │     └─ panes
      ├─ Active Worktrees
      │  └─ Worktree
      │     └─ セッション (1つ以上、tmux sessionと1:1)
      │        ├─ Agent implementation pane
      │        ├─ Agent consultation pane
      │        ├─ shell pane
      │        └─ test/dev-server pane
      └─ Inactive Worktrees
         └─ detected but no session shown in Overview
```

### 2.2 用語

| 用語 | 定義 |
|---|---|
| Project | Terminalに登録された1つのGit repository |
| Main / Project Root | worktree Taskとは別枠の、repository root用の常設作業空間 |
| Worktree | 1つの開発Taskを隔離するGit worktree |
| セッション | tmux sessionと1:1の作業空間。Project Rootと各Active worktreeに1つ以上開ける(§3.1) |
| 表示中のセッション | ウィンドウの端末に現在表示しているセッション。ウィンドウごとに1つ(§5.5) |
| メインwindow | Projectのセッションを表示するウィンドウ。複数あるときは、最後に使ったものを指す(§5.5) |
| tmux session | セッションに対応する独立した端末の実体 |
| pane | tmuxが管理する分割領域。Agent、shell、test watcherなどを実行 |
| Agent Terminal | tmux paneに表示される通常のAgent TUI。アプリの中心画面 |
| Viewer Drawer | Code、Diff、Evidence、Consultationなどを必要時だけ表示する補助領域 |
| Active | セッションをOverviewに表示する現在作業中のworktree |
| Inactive | Git上には存在するが、セッションを開いていないworktree |

### 2.3 Project Rootの位置付け

Project登録時に、Project Root用の常設tmux sessionを作成する。

ただし**bare repositoryをProject Rootに持つレイアウトでは、Project RootをP1の対象としない**。`repo.git`の周りにworktreeを並べる運用ではProject Rootに作業ツリーが存在せず、セッションのcwdもtmux sessionの作業ディレクトリも決められないためである。bare entryを除外する根拠は「安定IDを引けない」ことではない — bare repositoryでも`rev-parse --git-dir --git-common-dir`はrc=0で使える安定IDを返す(実測)。この場合Projectは`projectRoot == nil`となり、上位レイヤはProject Rootセッションを持たないProjectを正常系として扱う(§3.2)。bare Projectへ作業ディレクトリを与えるかどうかは、Project Rootの常設session自体を実装する段階で改めて決める。

Project Rootは次の用途を持つ。

- repository全体の調査
- Agentへの実装前相談
- `+ New Task`の開始地点
- `CLAUDE.md`、`.claude/`、Agent Skills、各種設定ファイルの試験・変更
- 通常のshell作業

Git上は通常のrepositoryとして書き込み可能とし、Read-onlyにはしない。ただしTask worktreeとの誤認を防ぐため、UI上で明確に区別し、未commit変更があれば目立つ状態表示を行う。

Project Rootで変更した設定を既存worktreeへ同期する専用機能は作らない。commit、merge、rebase、cherry-pick、コピーなどはAgentまたは通常Terminalから行う。

## 3. worktree lifecycle

### 3.1 作成

worktree作成は原則としてAgent側が担当する。

理由は、branch名、配置ディレクトリ、命名規則、base branchなどがProject固有ルールに依存するためである。Terminal UIは`git worktree add`の業務ルールを持たない。

```text
人がOverviewのProjectの見出しで新規セッションを選ぶ (+ New Taskに相当)
        ↓
TerminalがProject Rootで新しいtmux sessionを作り、表示中のセッションにする
        ↓
人がその端末で通常の対話型Agentを起動し、Taskを相談する
(「新規セッションで Agent を起動」を選んだときは、TerminalがProjectの起動コマンドを打ち込んで起動する)
        ↓
AgentがProjectの規則に従ってworktreeを作る
        ↓
Agentが`hostctl worktree open`を呼び、Terminalがworktreeをアクティブにしてセッションを作る(表示は切り替えない)
        ↓
AgentがそのセッションのシェルでProjectの起動コマンドを実行し、作業を渡す
        ↓
Project RootのAgentはここで処理を終える
```

**1つのworktreeとProject Rootには複数のセッションを開ける — 確定(2026-11-01、呼称は2026-11-08に改定)。** セッションはtmux sessionと1:1であり、1つのディレクトリにN個の独立したsessionを持てる。同日の「`+ New Task`でProject Rootの常設sessionにwindowを追加する」は撤回した。tmuxは同じsessionへattachした全クライアントで現在のwindowを共有するため、独立したsessionを用いることで、クライアントごとのgrouped session(`new-session -t`)を不要にする。

**新しいセッションの開き方 — 確定(2026-11-01、入口は2026-11-08、Issue #672に改定)。** 新規作成などの操作はOverviewの見出しの右クリックに集約する。割り当ての細部は§13の現在の推奨とする。2026-10-31(Issue #407)の「新しいタスク…」と「既存のProject Rootへ移るだけ」は、新しいsessionを作る操作に置き換える。

- 人の操作で開く新しいセッションは選んだ状態で開き、その端末にキーボードフォーカスを渡す。Agentが`hostctl worktree open`で作らせたセッションは表示を切り替えず、Overviewの行を増やすだけにする(確定、2026-11-08)。入力中に表示が変わると、打鍵が別のセッションへ入るためである。
- 新規セッションの項目は2つに分ける — 確定(2026-11-10、Issue #805。2026-11-01の「Agentは起動しない」を置き換える)。通常の項目は起動コマンドを付けずにsessionを作り、シェルだけを立ち上げる。Agentの起動はユーザーがその端末で行う。もう1つの項目は、Projectの起動コマンド(下記)でAgentも起動する。
  以下の起動の仕方は現在の推奨とする(2026-11-10、Issue #805の実装で選んだ既定)。
  - 起動コマンドはsessionのコマンドとして渡さず、sessionを作ったあと、そのセッションの対話シェルに打ち込んで実行する。シェルに打ち込むので、Agentが終わるとシェルのプロンプトに戻り、セッションは残る。シェルのrcを経るため、ユーザーが手で打ったときと同じ`PATH`とエイリアスで動く。
  - 打ち込むのは、その操作でtmux sessionを新しく作れたときの1回だけとする。同名のsessionが既にあってResume(§3.3)になったとき、選び直したとき、アプリを再起動したときは打たない。既存のセッションの入力欄や動いているAgentへ誤って入力しないためである。
  - 起動コマンドが未設定のProjectでは、Agentも起動する項目を無効にする。
- Agentも起動する項目は、メニュー項目とショートカット(既定⌘⇧N、§5.4)からも選べる — 確定(2026-11-12、Issue #1002)。表示中のセッションと同じディレクトリに開く。Project RootのセッションならProject Root、worktreeのセッションならそのworktreeである。表示中のセッションが無いとき、そのディレクトリでセッションを開けないとき、起動コマンドが未設定のときは無効にする。Agentを起動しない通常の項目には、今はショートカットを置かない(ユーザーの判断)。
  - 項目の名前と置き場所は§13の現在の推奨とする。
- session作成時には§4.2の`window-size`、§4.4の`history-limit`も設定する。
- Project Rootを持たないbare repositoryのProject(§2.3)では、Project Rootでの新規作成を無効にして理由を示す(#407)。worktreeと同じディレクトリでの新規作成は使える。

Agent(または`git worktree add`)が作ったworktreeは、検出されただけではActiveにならない。§3.2のとおりInactiveから始まり、人がOverviewでActive化を選ぶか、Agentが`hostctl worktree open`を呼んだときにセッションを開く。`+ New Task`で開くのはProject Rootのセッションである。

**Agentからの引き渡し — 確定(2026-11-08)。** Project RootのAgentは、実装の指示を受けたらProjectの規則でworktreeを作り、新しいworktreeのセッションへ作業を渡して自分は終える。これを既定の流れとする。同日の「Claude Codeは通常、自分のセッションの中でworktreeを作って移動する」「worktreeのためにセッションを開くのはユーザーが命令したときだけ」を置き換える。ユーザーの実装の指示を、セッションを作る命令とみなす。セッションのディレクトリがそのままworktreeになるので、OverviewとViewerの対象が正しく決まる。

- 入口は`hostctl worktree open --directory <worktree>`とする(§21.4)。Host上のAgentのための操作で、Clientの操作には含めない(§20.3)。アプリは`claude`などのAgentの種類を知らない。
- Agentの起動と作業の受け渡しはAgent側が行う。`hostctl worktree open`で作ったセッションでは、アプリはAgentを起動しない。アプリがAgentを起動するのは、上の「新しいセッションの開き方」でAgentも起動する項目を人が選んだとき(右クリックの項目か⌘⇧N)だけである(2026-11-10、ショートカットは2026-11-12)。
- Agentへの手順はClaude CodeのSkill Pluginで知らせる(§32の5のとおり、手順はAgent側に置く)。Skill PluginはSessionStart hookを持ち、窓口が使えるProject Rootのセッションにだけ、実装を指示されたらSkillを使うよう短く知らせる(Issue #817)。知らせるのは、そのディレクトリがアプリに登録されたProjectのときだけとする — 確定(2026-11-11、Issue #819)。`hostctl`に登録を確かめる読み取り専用の問い合わせ(`project check`、§21.4)を足し、hookの事前確認で使う。アプリが管理するsessionに印を付ける案と、`TMUX`が無ければ出さない案は採らない(後者は既定serverのpaneからの起動を防げない)。アプリが起動していない、応答が時間内に無い、この問い合わせを知らない古いアプリや`hostctl`である、のいずれでも登録を確かめられないので知らせない — 現在の推奨(2026-11-11、Issue #819)。アプリを終了しても窓口の変数はtmuxのglobal環境に残るが、この確認で知らせなくなる。Skillの事前確認も同じ問い合わせを使うので、古いアプリでは引き渡しを使わず、自分のセッションの中で続ける。Skill PluginのないAgentや、アプリが起動していないときは、従来どおり自分のセッションの中でworktreeを作って移動してよい(§32の1)。そのときの表示とViewerの対象は、そのセッションのディレクトリのままとする(§5.3)。
- 引き渡し済みの印 — 現在の推奨(2026-11-11、Issue #828)。Skill Pluginは`hostctl worktree open`に呼び出し元のpane(`$TMUX_PANE`)を`--from-pane`で渡す。アプリはセッションを新しく作れた(`created: true`の応答を返した)ときだけ、そのpaneを「引き渡し済み」として記録し、Overviewのそのpaneの行に専用の印を出す(§5.3、§13)。既存のセッションを返したとき(指示は送られない)は記録しない。§12.7のpaneのユーザー変数は使わない。記録はアプリの寿命だけ持ち、再起動で消える。同じpaneのAgentが次の指示で再び`Working`になったら記録を消す(§13)。渡し先のセッション名や、そこへ移る操作は出さない。
- **引き渡し先のセッションの目的 — 確定(2026-11-11、Issue #837)。** 引き渡すときにIssueの概要(Issueのタイトル)を渡し、アプリが新しく作ったセッションのpaneの`@awt_purpose`に書く(§12.7)。引き渡されたセッションでは`@awt_purpose`が空なので、目的欄にはClaude Codeが最初の指示(「Issue #828を読んで実装し、PRを出す」など)から作ったtitleが出て、何をするセッションかが分からなかった。`--prompt`にIssueのタイトルを含めてClaude Codeのtitleに任せる案は、titleをClaude Codeが作るので概要が入る保証が無く、採らなかった。
  - 渡し方 — 現在の推奨(2026-11-11、Issue #837)。Skill Pluginは`hostctl worktree open`の`--purpose`(§21.4)にIssueのタイトルを渡す。Issue番号や`#N`は入れない(どのIssueかはworktree名の見出しで分かる)。Issueが無い作業では、作業の概要を1行で渡す。アプリが書くのはセッションを新しく作ったとき(`created: true`)だけで、既存のセッションの目的は上書きしない。値が§12.7の目的の検査に通らなければ、セッションを作る前に拒否する。作った後に書けなかったときは、引き渡しを失敗にしない。

**Agentの起動コマンドはProjectごとにアプリで設定する — 確定(2026-11-08)。** `hostctl worktree open`の応答で返し、Agent側がそのコマンドをセッションのシェルで実行する。設定はアプリのUIからだけ変更し、`hostctl`のリクエストではコマンドを受け取らない。リポジトリ内のファイルには置かない。リポジトリの内容をHostで実行する口になるためである。未設定のときは`null`を返し、Skill Plugin側の既定を使う。人の操作で開くセッションでは、Agentも起動する項目を選んだときだけ使う(2026-11-10、Issue #805。2026-11-08の「人の操作で開くセッションには効かせない」を置き換える)。通常の新規セッションには効かせない。

**セッションを閉じる操作 — 確定(2026-11-01)。** 最初から開いていたセッションと、後から足したセッションは区別しない。

- 最後の1つ以外のセッションを閉じると、そのセッションも終了する。session内でshell以外のプロセス(Agentなど)が動いていれば、閉じる前に確認を出す。確認は対象のセッションを表示しているときだけ出す(2026-11-20、§3.4、Issue #1027)。
- worktreeの最後の1つを閉じるときだけ、§3.4のClose(4択と拒否条件)を出す。
- Project Rootのセッションは最低1つ残し、最後の1つは閉じられないようにする(閉じる操作を無効にする)。Project Rootは常設の作業空間であり(§2.3)、Inactiveにできないためである。

**モバイルの`+ New Task`もMacと同じ操作とする — 確定(2026-11-01)。** モバイルアプリ自身はGit worktreeを作らず、Agentも起動しない。Project Rootのディレクトリで新しいsessionを作り、そのsessionへattachする。Macのセッションはモバイルからもそのままattachでき、逆も同じである。作業PCのClient(§20.5)にも同じ扱いを当てはめ、モバイルを含むClientのsessionは`hostctl`を通してHostに作らせる(現在の推奨、2026-11-08。§20.3)。

**Agentがworktreeを作った後の、`+ New Task`で開いたProject Rootのセッションの扱い — 確定(2026-11-08)。** セッションは移動しない。Agentはそのsessionの中でworktreeを作り、そのままディレクトリを移して作業を続けてよい。そのセッションはProject Rootのセッションのまま残り、worktreeのセッションは作らない。Agentが`hostctl worktree open`で引き渡すときは、このセッションではAgentの処理が終わる。worktreeのセッションを開くのは、人がOverviewのActive化操作からActiveにしたとき、またはAgentが`hostctl worktree open`を呼んだときだけである。2つ目以降のsessionの名前とアプリ再起動後の復元は§3.5と§25で扱う。

### 3.2 検出とActive/Inactive

- TerminalはProjectに存在する全worktreeを検出する。
- OverviewにはProject RootとActive worktreeのセッションを表示する。
- 既存・過去・別用途のworktreeはInactiveとして保持できる。
- AgentがInactive worktreeの再利用を提案した場合、Terminalは候補を表示するが、Active化は人が選択する。Agentが`hostctl worktree open`を呼んだときは例外とする(§3.1)。
- Active/InactiveはGit自体の状態ではなく、Terminalが保持するUI／運用状態である。
- 検出できたが作業ツリーへ到達できないworktreeは`到達不能`として保持する。

**`到達不能`はActive/Inactiveと直交する第3の軸ではなく、表示上はInactive相当として扱う。** 表示先はActive/Inactiveの区別に従う — **Activeかつ到達不能**はOverviewの行を残し、グレーアウトして選択不可とする。**Inactiveかつ到達不能**はOverviewに出さず、Inactive worktreeの一覧に選択不可の項目として並べる (InactiveのセッションをOverviewに出さない規則が到達不能によって覆らない、の意)。attach先の作業ディレクトリが実在しない以上Active化できないが、可搬ボリュームやネットワーク共有へ置いたworktreeを`git worktree lock`することはgit自身が推奨しており、作業ツリーが一時的に消える運用は異常系ではなく通常運用に現れるためである。

**検出結果は「worktreeが消えた」と「今回は観測できなかった」を区別できる形で上位へ渡す。** 両者を同一視すると、ボリュームが戻ったときに同じworktreeが新規出現として扱われ、Active指定がInactiveへ落ちる。到達不能の間はTerminalが保持しているActive/Inactiveをそのまま保つ。

**新規出現したworktreeは自動でActiveにしない — 確定(2026-11-08)。** Project登録後の初回スキャンで見つかったworktreeも、観測中に新しく現れたworktreeも、Inactiveから始める。Agentが作ったworktreeも例外ではない。Active化は人がOverviewで選ぶ操作と、Agentが`hostctl worktree open`を呼んだとき(§3.1)に限る。検出だけでセッションが増えることはない。2026-11-08以前は、観測中に新しく現れたworktreeを自動でActiveにし、Agentが作ったworktreeを自動でセッションにしていた。この変更で、`+ New Task`から作られたworktreeは人が選んでActiveにする手間が増える。

#### 3.2.1 アプリ停止中の増減

Active/Inactiveはアプリの再起動を跨いで復元する。復元した状態と起動直後のスキャン結果が食い違う場合、
**アプリが停止していた間は「観測中」に含めない**という一点から次の2つが決まる。

- 停止中に現れた (= 保存済み状態に無く、起動時のスキャンに在る) worktreeは`Inactive`から始める。
  観測中に現れたworktreeと同じ扱いで、自動でActiveにはしない(2026-11-08)。
- 停止中に消えた (= 保存済み状態に在り、起動時のスキャンに無い) worktreeは、起動直後の1回目のスキャンでは
  保存済み状態から落とさず、`到達不能`として保持する。1回目のスキャンは前回の観測を持たないため「削除された」と
  「一時的に到達できない」を区別できず、区別できないものをユーザーのActive指定を捨てる側へ倒さない。

**起動後の観測でも見つからなければ消失とする — 確定(2026-11-02)。** 2回目以降のスキャンでもgitの一覧に無い
worktreeと、作業ツリーのディレクトリが存在せずgitが`prunable`とするworktreeは、消失として保存済み状態から
落とし、Active指定も消える。ディレクトリを後から戻しても、Activeには自動では戻らずInactiveから始まる。
gitが一覧に出し続ける到達不能 (`git worktree lock`済みで作業ツリーが無い、ディレクトリが在るが入れない) は
§3.2の`到達不能`として保持し、再び見つかればそのときのActive/Inactiveをそのまま回復する (新規出現としては
扱わない)。作業ツリーが一時的に消える運用 (可搬ボリューム・ネットワーク共有) は、§3.2のとおりgit自身が推奨する
`git worktree lock`で表す。Issue #481の実機検証で、unlockedのworktreeのディレクトリを停止中に動かすと
Active指定が消えることが分かり、それを仕様として受け入れた(以前は停止中に消えたものを一律に保持すると
定めていた)。

### 3.3 Active化とtmux

Active化するworktreeに既存tmux sessionがあればResumeする。sessionがなければ、Terminalが自動作成せず、新規作成するか人に確認する。Agentが`hostctl worktree open`を呼んだときは、呼び出しそのものを新規作成の指示とみなして確認を挟まない(§3.1)。

**「人に確認する」の範囲 — 確定(2026-11-02、2026-11-08に改定)。** OverviewのProjectの見出しのActive化操作(現在の推奨、§13)からworktreeを選んでActiveにしたときは、確認の画面を挟まずにsessionを作る。選ぶ操作そのものを新規作成の明示操作とみなすためである。新規出現したworktreeは自動でActiveにしないので、この場合は残らない(2026-11-08)。

確認を出すのは、下の「起動時の復元でsessionが消えていたセッション」だけである(Issue #526)。

worktreeのActive状態とtmux sessionの存在は独立して扱う。

**Resume時の設定修復 — 確定(2026-10-08)。** 既存sessionへResumeするとき、Terminalがsession生成時に
適用するはずのoption(§4.2の`window-size`など)が**未設定**なら適用し直し、ユーザーが別の値を設定して
いれば上書きしない。生成が途中で中断されるとoptionを適用し損ねたsessionが残り、Resumeがそれを
そのまま使い続けるためである(Issue #322)。`history-limit`(§4.4)は既存paneへ遡及しないので対象外とする。
「未設定」は`show-options -w -t =<名前>: window-size`の出力が空であることで判定する(2026-11-03、tmux 3.8で計測。
ローカルとCIがどちらも3.8であるため、ユーザーの決定で3.8だけを計測した)。設定済みなら`window-size <値>`が返り、
でたらめなoption名はrc=1の`invalid option`になるので未設定と区別できる。`-q`を付けるとこの区別が消えるので付けない。
`window-size`は選択肢型のoptionで空文字の値を取れないため、未設定と空文字の取り違えは起きない。globalだけを変えた
ユーザーのsessionは未設定として扱う。生成時もglobalを見ずにwindow単位で入れるのと同じ扱いである。

**修復の対象はResumeの時点のcurrent window — 確定(2026-11-03)。** `=<名前>:`が指すcurrent windowだけを見て、
未設定ならそこへ入れる。§4.1の1 worktree = 1 windowの運用ではcurrent windowがアプリの作ったwindowである。
ユーザーがtmuxのキーでwindowを足した場合は、足した未設定のwindowへ`smallest`を入れることも、アプリのwindowを
直し損ねることもありうる。全windowを対象にする案と、作ったwindowのIDを保存する案は、この運用の外の場合のために
変更が大きくなるので採らない。

**例外: `detach-on-destroy`は無条件に入れ直す — 確定(2026-11-03)。** Terminalはsession生成時に、session単位で
`detach-on-destroy on`を設定する。Resumeのたびにも、未設定かどうかを問わず`on`を入れ直し、そのsessionに
ユーザーが設定した値も上書きする。`off`や`previous`のままだと、セッションが消えたときにclientが別の
sessionへ移り、打鍵がそちらへ入るためである(Issue #491、tmux 3.8で実測)。誤入力の経路を塞ぐことを、ユーザーの
値を残すことより優先する。session単位の設定はglobalより優先されるので、ユーザーのglobal設定(`-g`)は変えない。
入れ直しに失敗してもattachは止めない。

**sessionの用意に失敗したセッション — 確定(2026-10-08)。** 失敗理由とともに`再試行`操作を表示し、
ユーザーが押したときだけ外部プロセスを実行する。自動では再試行しない。一時的な失敗や権限の誤判定で
セッションがアプリの再起動まで使えなくなるのを防ぎつつ、失敗のたびに外部プロセスを撃ち続けるループを
作らないためである(Issue #323)。

**表示中にattachが終わったセッション — 確定(2026-10-08)。** detachやsessionの外部終了でattachが終わった
セッションは端末を覆って再接続の操作を出し、ユーザーの明示操作で再接続する。sessionが残っていればResumeし、
消えていれば§4.2／§4.4を満たすsessionを作り直す。作り直したsessionに元のAgentプロセスは戻らない。
自動では再attachしない — detachはtmux利用者の意図的な操作であり、自動で戻すとアプリ内からdetachする
手段が無くなるためである(PR #327)。

**起動時の復元でsessionが消えていたセッション — 確定(2026-11-02)。** 再起動後に復元したセッション(ActiveなworktreeとProject Root)の
sessionが消えていたら、セッションを選んでもsessionを黙って作らず、上の「表示中にattachが終わったセッション」と同じ再接続の
操作を出す。ユーザーが押したときだけ§4.2／§4.4を満たすsessionを作り直す。本節の冒頭の「sessionがなければ自動
作成しない」を復元の経路にも当てはめるもので、前のAgentプロセスが消えたことにユーザーが気づけるようにするため
である(Issue #481の実機検証で、セッションの選択だけで確認なしに作り直していたことが分かった)。

**attachが終わったセッションは自動では閉じない — 確定(2026-10-08)。** detachでもsessionの消失でも、セッションは
上の再接続の操作を出したまま残る。セッションが消えるのは人が`Close`したとき(§3.4)だけである。上の
「自動では再attachしない」と§3.4の「人がCloseを実行したときだけInactiveへ移す」から導かれる。

**ただし、同じディレクトリに他のセッションが残っているセッションが外部から終了したときは、そのセッションを
自動で閉じる — 確定(2026-11-01)。** そのディレクトリの最後の1つのセッションは、上のとおり再接続の操作を
出して残す(閉じるのは§3.4の`Close`)。最初のセッションと後から足したセッションは区別しない(§3.1)ので、
判定は「どのセッションか」ではなく「同じディレクトリに他のセッションがあるか」で行う。detachで終わった場合は
sessionが残っているので、最後の1つでなくても閉じず、上の再接続の操作を出す。

### 3.4 完了とClose

Agentの実装完了やPR作成完了だけではworktreeをInactiveにしない。完了状態を表示し、PRレビュー後の追加修正を可能にする。

最終的に人が`Close`を実行したときだけInactiveへ移す。**Closeは、worktreeの最後のセッションを閉じるときの操作とする — 確定(2026-11-01)。** 最後の1つ以外のセッションを閉じてもworktreeはActiveのままで、そのセッションだけが終わる(§3.1)。Close時には次の処理を選択できる。

1. UI上でInactiveにするだけ
2. Inactive化し、tmux sessionも終了する
3. Inactive化し、tmux sessionを終了し、worktreeも削除する
4. 3に加えて、対応branchも削除する

削除を選ばない限り、tmux sessionとworktreeは保持する。

**Closeの確認(上の選択肢と、下の検査・拒否を示すパネル)は、対象のworktreeのセッションを表示しているときだけ
出す — 確定(2026-11-20、Issue #1027)。** 同じProjectのほかのworktreeやProject Rootのセッションへ切り替えて
いる間は出さず、対象のworktreeのセッションへ戻れば出す。§3.1の、最後の1つ以外のセッションを閉じる前の確認も
同じく、対象のセッションを表示しているときだけ出す。それまではどちらもProjectに1つの状態として持ち、表示中の
セッションと無関係に端末の上へ出していたため、あるworktreeで出した確認が、ほかのworktreeのセッションへ
切り替えても出たままだった(ユーザーの報告)。

隠している間の扱い — 現在の推奨(2026-11-20、Issue #1027)。隠すだけで破棄せず、戻れば同じ段階(検査中・選択・
実行中・結果)と選んだ内容のまま出す。Projectごとに同時に開けるCloseの確認は1つのままとする。Overviewの右クリック
で表示中でないセッションの「セッションを閉じる」を選んだときは、そのセッションへ表示を切り替えてから確認を出す
(§13)。切り替えずに出すと隠れたままになり、確認が出ていることに気づけないためである。対象のworktreeのセッションが
もう無いときは、表示中のセッションによらずCloseの確認を出す。worktreeの削除まで進んだ後にbranchの削除などで止まった
Closeは、対象をInactiveにして隣のセッションへ表示を移してから結果を出すので、対象を表示しているときだけに限ると
その結果を見る手段が無くなるためである。

**4はbranchがマージ済みの場合にだけ選択できる。** 未マージbranchの削除はTerminalから行わず、§17.2のとおりAgentまたは通常Terminalに委ねる。Closeの後始末としてのマージ済みbranch削除だけを例外として認め、任意のbranchを消せる汎用機能にはしない。

**「マージ済み」の判定は、ancestor判定(既定branchへfast-forwardで到達できるか)だけでなく、patch相当の
同一性(squash merge)も検出する — 確定(2026-09-08)。** squash mergeはancestor判定に現れない別commitとして
既定branchへ入るため、ancestor判定だけでは検出できず、未マージのbranchが誤って削除不可のまま残るか
検出漏れが起きる。判定は外部git CLIの出力に依存するため、実装時に隔離環境での計測で検証する。
Closeの安全確認が読むgitでは`refs/replace/`と`info/grafts`を無効にする。どちらも履歴の見かけを書き換えるので、
効いたままだと未マージのbranchをマージ済みと判定し、選択肢4の`-D`で消しうるためである(Issue #384)。

**選択肢4の削除は`git branch -D`で行い、対象はアプリが「マージ済み」と判定したbranchに限る —
確定(2026-10-08)。** `git branch -d`はsquash mergeをマージ済みと認めず、上流branchが削除されて
`git fetch --prune`された後(PRのマージ後にCloseする最も普通の状況)は削除を拒否する(git 2.50.1で実測)。
判定と実行で「マージ済み」の定義が食い違ったままでは、選択肢4はsquash merge運用で必ず失敗する。
そこでアプリ自身のancestor／patch同一性の判定を根拠に`-D`で削除する。squash mergeと判定したbranchでは、
実行前の確認で「gitはこのbranchを未マージと見なしているが、squash mergeと判定したため強制削除する」
ことを明示する。実行順(session終了→worktree削除→branch削除)と、最初の失敗でそれ以降を実行しない
扱いは変えない。branchの削除だけが失敗してもbranchは残り、データは失われない(Issue #359)。

**HEADがbranchを指していない(detached HEAD)worktreeでは、Closeの3と4を拒否し、1と2だけを選べるようにする
— 確定(2026-11-13、2026-09-08の「選択肢1〜4のすべてを拒否する」を置き換え)。** 3と4は、下記の検査(警告して
続行可)より強い扱いとして、確認では済ませない。detachedには`git worktree remove`が`--force`なしでも成功し、
そこに積んだcommitはgc後に失われる(下記、Issue #354)ためである。一方、1と2はworktreeもcommitも消さないので
拒否しない。すべてを拒否していた間は、detached HEADのまま作業を終えたworktreeを、branchを作るまで
Inactiveにもできなかった(2026-11-13、rebaseの後にdetachedのままcommitしてremoteのbranchへpushした
worktreeで起きた)。下記の作業途中の拒否は1と2にも効くので、作業途中の状態があれば1と2も拒否する。

**detached HEADで3と4を拒否するときの案内は、作業途中の状態の有無で分ける — 確定(2026-11-13)。** 作業途中の
状態が無くdetachedなだけのときは、`git switch -c <名前>`でbranchを作ってから閉じるよう案内し、HEADを含む
remote branchがあればそれも示す。そのcommitがremoteに残っていることを、ユーザーが削除の前に判断できるように
するためである。rebase／mergeなどを完了するよう促す案内は、作業途中の状態があるときだけ出す(下記)。
3を、HEADがどれかのrefから辿れることなどを条件に許す案は採らず、保留とする(§25)。

**拒否の対象は、detached HEADに加えて作業が途中のworktree全般とする — 確定(2026-10-08)。**
merge／cherry-pick／revert／rebase／bisect／`git am`の途中状態と、連続cherry-pick・revertの衝突を
解決した後に残る未完了のsequencerを持つworktreeは拒否する。merge・cherry-pickの
衝突中はHEADがbranchを指したままで(`worktree list --porcelain`が`branch`行を出す。git 2.50.1で実測)、
detached HEADの条件では捕まらず、未commit変更の警告を承諾すれば`--force`付きで削除されてしまうため
である。途中の操作を完了または中止するよう促す。途中状態は対象worktreeの管理ディレクトリ
(`<common>/worktrees/<名前>`)で観測する。`MERGE_HEAD`／`CHERRY_PICK_HEAD`／`REVERT_HEAD`は
`rev-parse --verify`でgitに問い(reftable形式のrepositoryでは後2者がファイルとして現れないため)、
`rebase-merge`／`rebase-apply`／`BISECT_LOG`／`sequencer`はファイルの有無で見る。`git status`は使わない
(porcelain出力ではmerge・cherry-pick・revertの衝突が区別できず、bisectは何も出さない。git 2.50.1で
実測、Issue #355)。観測できなかった場合は作業途中として扱い、拒否する。

**この拒否は計画時と実行直前の2回判定する — 確定(2026-10-08)。** 実行層はsessionを終了する前に
対象worktreeのHEADと途中状態を読み直し、detached、計画時と別のbranch、作業途中のいずれかであれば
何も実行せずに中止する。ただし1と2の計画では、detachedと計画時と別のbranchを中止の理由にせず、作業途中
だけで中止する(1と2は何も削除しないため。2026-11-13)。計画から実行までの間にAgentがrebaseを始めた場合や、保存から復元した陳腐化
したbranchで計画を作った場合に、detached HEADのworktreeが削除されるためである。detachedには
`git worktree remove`が`--force`なしでも成功し、そこに積んだcommitはgc後に失われる(git 2.50.1で実測、
Issue #354)。branch削除を含む計画では、マージ判定に使ったbranch先端のcommitを計画に載せ、実行直前に
先端がそれと一致することも確かめる。`-D`は未マージのcommitも消すので、判定の後にbranchへ積まれた
commitをマージ済みという古い判定のまま削除しないためである(Issue #359)。sessionを終了するまでは
Agentが動いておりこの照合の後にもcommitを積めるので、worktree削除の後、`-D`の直前に先端をもう一度
読み、一致しなければ`-D`を実行せずbranch削除の失敗として返す(branchは残る)。残存リスクとして受け入れる
のは、先端については2段目の照合で読んでから`-D`を実行するまでの窓、HEADと途中状態については読み直し
からworktree削除までの窓である。

**`git worktree lock`されたworktreeと、submoduleを含むworktreeでは、3と4を計画の段階で拒否し、
1と2だけを選べるようにする — 確定(2026-11-05、Issue #251)。** どちらも`git worktree remove`が
必ず拒否する条件であり、実行順(session終了→worktree削除)のままgitの失敗に任せると、tmux sessionだけが
終わってworktreeが残る。lockされたworktreeは`--force`を1つ付けても拒否され(`-f -f`が要る)、
submoduleを含むworktreeは`--force`なしで拒否され、`--force`を付けるとsubmoduleごと消える(git 2.50.1で実測)。
lockはユーザーが意図して付けたもの(可搬ボリューム上のworktreeでgit自身が勧める運用、§3.2)なので、
アプリは`-f -f`でlockを外さない。lockの理由を表示し、shellでunlockしてから閉じるよう案内する。
submoduleの中の未commit・未pushをアプリは検査していないので、submoduleごと消してよいと言える根拠が無い。
shellで削除するよう案内する。ここでいう「submoduleを含む」は、gitが削除を拒否する条件と同じく、
対象worktreeの管理ディレクトリ(`<common>/worktrees/<名前>`)に`modules`ディレクトリがあるか(空でもよい。通常ファイルならgitは削除する)、indexのgitlinkの位置に
`.git`があることを指す。初期化していないsubmoduleはgitが`--force`なしで削除するので対象にしない
(git 2.50.1で実測: 未初期化はrc=0、初期化済み・`deinit`後・別途cloneした形はrc=128)。計画の後にlockされた場合やsubmoduleが追加された場合も、session終了の
前に同じ理由で止まるよう、上の拒否と同じく実行直前にも読み直す。HEADと途中状態と同じく、読み直しから
worktree削除までの窓は残存リスクとして受け入れる。未commit変更の警告を承諾して`--force`で消す計画では、
この窓にsubmoduleが初期化されると、gitは拒否せずsubmoduleごと消す(`--force`はsubmoduleの検査を飛ばす。
git 2.50.1で実測)。

**3と4は実行前に未commit、未push、未mergeを検査し、該当すればユーザーへ警告して明示的な確認を求める。** 検査の結果は「実行を機械的に禁止する条件」ではなく、確認のうえ続行できる警告として扱う。gitの`worktree remove`はuntracked／変更ありを拒否するが、未pushと未mergeは止めないため、gitの失敗に任せるだけでは安全確認にならない。

| 検査 | 判定 |
|---|---|
| 未commit変更 | 対象worktreeに変更またはuntrackedファイルがある |
| ignoredファイル | 対象worktreeにgitignore済みのファイルがある |
| stash | 対象branchの名前で作られたstashがある(detached HEADでは対象外) |
| branchを決められないstash | 件名が`WIP on <branch>: `／`On <branch>: `の形でない、またはbranchが`(no branch)`のstashがある(repository全体で共有) |
| 未push | 対象branchがupstreamを持たない、またはupstreamより先行している |
| 未merge | 対象branchがProjectの既定branchへマージされていない |

**ignoredファイルを独立した検査にするのは、`git worktree remove`が`--force`なしでこれらを消すため
である。** 実測では、`.gitignore`済みの`.env`を持つworktreeが「変更なし」と判定され、
`worktree remove`はrc=0で`.env`ごと削除した。task worktreeがper-worktreeの`.env`やローカル設定を
持つのは普通の運用であり、「変更なし」と表示したまま消えるのは、この節が防ごうとしている事故
そのものである。

**ignored検査は他の検査と別のgit呼び出しで行い、その失敗を他の検査へ波及させない。**
`--ignored`を付けたstatusの出力は、`*.o`／`*.pyc`／`*.log`のようにファイル単位で一致するignore
パターンの下で際限なく増える(実測: ignoredファイル11,000件で8.56 MiB。`node_modules/`のように
ディレクトリ自身が一致する形は1レコードに畳まれるので増えない)。出力上限を超えると実行層は
切り詰めではなく失敗を返すため、1回のstatusに相乗りさせると、**ignoredの在庫が未commit検査を
道連れにする**。未commit検査は`git worktree remove`が実際に拒否する唯一の条件であり、ignoredの
量とは無関係に答えられなければならない。2回のstatusが別時点のworktreeを見ることは許容する
——どちらも実行を禁止する条件ではなく警告だからである。

**stashの検査は、`git worktree remove`がstashを消さないのに、消した後はそのworktreeの作業として
辿れなくなるためである。** stashは全worktreeで共有される(`refs/stash`はcommon dir)ので、linked worktreeで
stashした後の`worktree remove`はrc=0で、stashは残る(git 2.50.1で実測)。持ち主は`git stash list`の件名
(`WIP on <branch>: `／`On <branch>: `)から決め、branch名をバイト列として比べる。件名は作った時点の
branch名しか持たないので、同じbranch名で作られた別の作業のstashも数えうる。警告の文言は
「この worktreeのstash」ではなく「branch <名前>の名前で作られたstash」とする。detached HEADの
worktreeは件名から持ち主を決められないので対象外にする。件名からbranchを決められないstash
(autostash・detachedの間に作ったもの・`git stash store`の既定や任意の件名など、`WIP on <branch>: `／`On <branch>: `の形でない件名)は別に数え、1件以上あるときだけ
別の文言で知らせる(確定 2026-11-09、Issue #640)。stashは全worktreeで共有されるので、この種のstashが1件残っていると、どのworktreeのCloseでも警告が出て、確認が要る選択肢では確認のチェックが必要になる。改名したbranchのstashは件名が旧名のままなので
別のbranchのものと区別できず、数えない。
ignoredと同じく別のgit呼び出しで行い、その失敗を他の検査へ波及させない。

**upstream設定を持ちながら追跡refが存在しない状態は、未pushともpush済みとも別の第三の状態として
扱う。** git status porcelain v2はこのとき`# branch.upstream`を出しながら`# branch.ab`を出さない
ため、先行しているかを答えられない。これを検査の失敗として扱うと毎回「検査に失敗しました」を出す
ことになるので、確定した状態として表示する。

この状態に落ちる原因は1つではない。上流branchが削除されて`git fetch --prune`が走った直後(PRが
マージされてユーザーがCloseを押す最も普通のタイミング)と、upstream設定だけあって一度もpushして
いない場合の**両方**がここへ来る。後者は未pushそのものである。gitの出力からこの2つを区別すること
はできない(実測。`status.aheadBehind`や`--no-ahead-behind`はporcelain v2では影響しない)ため、
**表示は「追跡先が消えた」と読める文言にせず、「追跡refが無く先行しているか判定できない」に留める。**
削除前の警告としてはどちらの原因でも出す。

**Projectの既定branchは`git symbolic-ref --quiet refs/remotes/origin/HEAD`で決め、得られなければ
main worktreeがその時点でチェックアウトしているbranchを使う。** remoteがあってもなくても決まり、
branch名を`main`／`master`などに決め打ちしない。`--quiet`を付けるのは、`origin/HEAD`が無いときに
素の`symbolic-ref`が`fatal:`とrc=128を返し、通常の失敗と区別できないためである(実測:
`--quiet`ではrc=1)。

`origin/HEAD`はgit 2.46以降`git fetch`が作成・更新するため、cloneしていないremoteでも最初のfetchで
生え、上流の既定branchの改名にも追従する(実測)。それでも陳腐化し得る経路は残るが、そのとき
main worktree側へ落とすと、一時的に別branchをチェックアウトしているmain worktreeで判定がずれる。
**`origin/HEAD`が値を返す限りその値を使い、main worktreeへは落とさない。**

**フォールバックするのは`origin/HEAD`が「無い」ときだけで、「壊れている」ときはしない。**
値が`refs/remotes/<remote>/`で始まらないなど解釈できない場合は、main worktreeへ落ちずに判定不能と
する。壊れた値を黙って捨てて別の答えを出すと、既定branchの出どころがユーザーに見えないまま
削除可否が決まる。

どちらの経路でも既定branchを特定できなければ、未mergeを「マージ済み」と誤って判定せず、
**判定不能として削除前に警告する**。

**Overviewのマージ済みの印(§5.3)の判定は、一度マージ済みと判定したbranch先端の答えを使い回し、GitHubに
アクセスしない — 確定(2026-11-11、Issue #879)。** 判定そのものは上のClose用と同じもの(ancestor判定と
squash mergeの検出、`refs/replace/`と`info/grafts`を無効にして読む)を使う。一度マージ済みと判定した
branch先端は、既定branchが先へ進んでも判定し直さない。鍵はbranch先端のcommit(とProject)とし、既定branchの
先端を含めない。未マージと判定不能は、既定branchが動けば判定し直す。未マージのbranchではsquash mergeの
走査が上限300に張り付き1回約5秒かかる(git 2.50.1で実測、Issue #366)ため、既定branchが動くたびに全worktree
を判定し直す費用を避ける。判定は`gh`も`git fetch`も呼ばず、ローカルのref(上の規則で決めた既定branch)
だけを読む。したがって印の新しさは、ユーザーや`scripts/wf-pr-merge.sh`などが行うfetch／pullで既定branchの
refが更新されることに依存する。worktreeはrefを共有するので、どのworktreeでfetchしても全worktreeの判定に
反映される。アプリはfetchしない。fetchはリモート追跡refを書き換えるので、pull／pushと同じくAgentまたは
通常Terminalに委ねる(§17.2)。

**印の判定の細部 — 現在の推奨(2026-11-11、Issue #879)。**

- **Closeの選択肢4はこの使い回しを使わない。** Closeは従来どおり、branch先端・既定branch先端・走査上限の
  組を鍵に判定し直す(Issue #366)。選択肢4は`git branch -D`で消すので、既定branchが巻き戻った後に古い
  「マージ済み」で消すとcommitを失うためである。そのため、既定branchが巻き戻ったときや、squash mergeの
  commitが走査上限より古くなったときは、Overviewに印が残ったままCloseでは未マージと判定され、選択肢4が
  出ないことがある(安全側)。既定branchの巻き戻りは印の側では検出せず、受け入れる。
- **ancestor判定でマージ済みとなったbranchでも、先端が既定branchのfirst-parentの列の上にあれば印を出さない。**
  作っただけでcommitの無いbranchは既定branchの祖先なので、ancestor判定ではマージ済みになる。実装役がcommit
  せず最後にまとめてcommitする運用では、作業中のworktreeの大半に印が出てしまう(Issue #879のレビューで計測)。
  先端が作成時のcommitから動いたかでは見分けられない。commitの無いbranchを既定branchへfast-forwardで追従させる
  (`scripts/wf-sync-main.sh`など)と先端は動くが、既定branchのfirst-parentの列の上に留まるためである。
  first-parentの列の上にあるかで見ると、作っただけ・commitなしでの追従・reflogの無いbranchでは出ず、
  `--no-ff`のmergeとsquash mergeでは出る(git 2.54.0で計測)。**fast-forwardでmergeしたbranchにも印は出ない**
  (commitが既定branchのfirst-parentの列に並ぶため)。これは受け入れる制約とする。squash mergeの根拠には
  この条件を掛けない(squashの検出は、branchの変更内容が空でないことを既に求めている)。この条件が覆うのは、
  既定branchのfirst-parentの列の上から作ったbranchだけである。次の2つの形では、commitの無いbranchにも
  印が出る(Issue #913)。これも受け入れる制約とする。
  - 列の外のcommitから作ったbranch。`--no-ff`でmerge済みのbranchの先端から作ったbranch(git 2.54.0で計測)や、
    squash merge済みのbranchの先端から作ったstacked branch(元のbranchと同じ先端なので、元のbranchに印が出て
    いれば同じく出る)がこれに当たる。`--no-ff`の形では、印は作った直後から出る。
  - 既定branchが、第1親を別の系列とするmerge(foxtrot merge)をfast-forwardで取り込んだ後のbranch。
    取り込む前は列の上にあって印が出なかったbranchも、取り込んだ後の判定し直しで列から外れて印が出る
    (git 2.54.0で計測)。

  どちらの印も、先端が動くまで残る(マージ済みの答えは先端で覚えるため)。受け入れる理由は3つある。
  1つ目に、列の外の形はグラフから見分けられない。判定の入力は2つの先端だけで、答えも先端を鍵に覚える
  (上記の確定事項)。そのため、マージ済みのbranchと同じ先端を指すbranchは、必ず同じ答えになる。
  2つ目に、foxtrot mergeは既定branchにmerge commitをfast-forwardで載せる運用(`git pull`のmergeをpushする
  など)で起きる。squash mergeしか使わないこのリポジトリの運用では起きにくい。3つ目に、印を見てCloseの
  選択肢4で消しても、元のbranchをCloseするときより多くは失われない。`--no-ff`とfoxtrot mergeの形では先端が
  既定branchの祖先なので、既定branchに無いcommitは消えない。squash merge済みのbranchから作った形で消える
  のは、squash mergeで内容が既定branchに入ったcommitだけである。作業ツリーの未commit変更は、Closeの3と4が
  上の安全確認で検査して警告する。branchのreflogで「作ってからcommitしていない」を見分ける案は採らない。
  reflogの無いbranchでは見分けられないうえ、先端で答えを使い回す確定事項をworktreeごとの判定に変えることに
  なるためである。

  逆に、shallowなrepositoryでは、`git rev-list --first-parent`の列がshallowの境界で途切れて列の上に
  あるかを決められないため、マージ済みでも印が出ないことがある(Issue #912)。この問い合わせの出力が
  上限(8 MiB、約10万commit)を超えたときも、判定不能として印が出ない(Issue #913)。出力の長さは、
  既定branchからfirst-parentを辿って先端の祖先に当たるまでのcommit数で決まる。走査がrootまで行き過ぎた
  場合(下記)はrootまでの数になるので、大きなrepositoryでは、列が短くても上限を超えることがある。
  無関係な履歴を`--allow-unrelated-histories`で取り込んだbranchや、commit日時のずれで走査がrootまで
  行き過ぎたbranchには、印が出る(git 2.54.0で計測、Issue #912)。
- 判定不能も、branch先端と既定branch先端の組が前回と同じ間は判定し直さない。判定不能のworktreeで数秒の
  走査が観測のたびに回り続けるのを避けるためである。取り消しで終わった判定は記録しない。
- 重い判定はアプリ全体で1件ずつ順に回し、UIを止めない。判定の1周の始めに全worktreeのbranch先端を読み、
  先端が変わったworktreeの印は判定し直しを待たずに外す。周の途中に来た観測の要求は最後の1つにまとめ、
  その周の後に回す。既定branchが動いた直後の周は、未マージのworktreeの数だけ約5秒の走査が並ぶので、
  その間に積んだcommitで印が外れるのは次の周になり、数十秒遅れうる。
- マージ済みと判定した先端の記憶はアプリの寿命だけ持ち、worktreeが一時的に見えなくなっても捨てない
  (件数の上限を超えたら古いものから捨てる)。アプリを再起動すると判定し直すので、squash mergeのcommitが
  走査上限より古くなっていれば、印は出なくなる。

### 3.5 安定IDとtmux session命名

**worktreeの安定IDは、そのworktreeの管理ディレクトリの絶対パスとする。** 通常のworktreeでは`<git common dir>/worktrees/<name>`、Project Rootでは`<git common dir>`そのものである。

作業ツリーのパスやbranch名を識別子にしない。branchはworktree内で切り替えられ、作業ツリーのパスは`git worktree move`で変わるためである。管理ディレクトリ名はどちらの操作でも不変であることを実測で確認している。

tmux session名は安定IDだけから決定的に導出する。**作業ツリーのパスもbranch名も導出に使わない。**

```text
awt-<slug>-<安定IDのSHA-256先頭8桁>
```

`slug`は安定IDの最後のパス要素を、`[A-Za-z0-9_-]`以外の**Unicodeスカラをそれぞれ**`_`へ置換して
作る。通常のworktreeでは`git worktree add`時のディレクトリ名がそのまま残るため人が読める。

- 置換結果が`_git`になった場合に限り、一つ上のパス要素を使う。Project Rootの安定IDは
  `<git common dir>`、つまり通常`<repo>/.git`であり、そのままでは全ProjectのProject Rootが
  `awt-_git-<hash>`になって`list-sessions`から読めなくなるためである。判定は「`.git`由来か」では
  なく「置換結果が`_git`か」で行う。`.`は置換で消えるので由来を区別する情報が残らない。
- 置換結果が32文字を超えたら先頭32文字で切り詰める。識別はhashが担い、slugは人が
  `list-sessions`を読むためだけのものである。
- パス要素が1つも無いなど置換結果が空になる場合は`worktree`を使う。`awt--<hash>`は読めない。

置換をCharacter(書記素クラスタ)単位ではなくUnicodeスカラ単位で行うのは、書記素の分割規則が
Unicodeの版に依存し、**OSを更新すると同じ安定IDから別のsession名が出る**ためである。それは
この節が防ごうとしている二重session生成そのものになる。

導出元を安定IDに閉じるのは、**名前の決定性がResume(§3.3)の前提だから**である。作業ツリーの
basenameをslugに使うと、安定IDが不変であるはずの`git worktree move`で名前が変わり、移動後に
同じworktreeへ二重にsessionを作ってしまう。

Project Rootのsessionも同じ規則で導出し、別体系の命名規則を設けない。

**同じディレクトリに2つ目以降のsessionを作るときは、上の導出結果に接尾辞を足して区別する — 確定(2026-11-01)。** 1つのworktreeとProject Rootに複数のセッションを開ける(§3.1)ので、安定IDだけでは名前が1つに決まらなくなった。接尾辞はセッションを区別するための導出の一部であり、下の「既存sessionと衝突した場合に連番などで回避しない」とは別の話である。§2.3のとおりProject RootはTask worktreeと別枠だが、識別子としては同じ導出規則に載せたほうが衝突回避も再現も一箇所で済む。接尾辞の形は未確定とする(§25)。

**アプリを再起動したら、tmuxに残っている2つ目以降のsessionを命名規則から見つけ直してセッションを復元する
— 確定(2026-11-01)。** セッションを閉じるとそのsessionも終わる(§3.1)ので、閉じたつもりのセッションが勝手に
戻ることはない。

**接尾辞の形 — 現在の推奨。** 導出名の後ろに`-<n>`(nは2〜9999の10進数)を足す。nは、作る時点で同じ
導出名に付いている接尾辞の最大値に1を足した値とする(空いた番号を詰めない。復元したセッションをnの昇順に
並べると作った順になるため)。nに先頭の0は付けない。導出名は8桁のhashで終わり、nは4桁以下なので、
`^<導出名>-([2-9]|[1-9][0-9]{1,3})$`は他のworktreeの導出名(末尾が8桁のhash)と取り違えない。32文字の切り詰めはslugにだけ掛かり、接尾辞には
掛からない。`.`と`:`は接尾辞に現れない。

`.`と`:`は生成名から必ず除外する。tmux 3.4の実測では、session名の`.`と`:`はどちらも`_`へ置換されて格納され、`a.b`と`a:b`が同一session名へ衝突する。さらに`has-session -t "=a.b"`は`.`をwindow指定として解釈するため、`.`を含む名前は完全一致でも引けない。

正規化とhashを組み合わせるのは、人が読める部分を残しつつ衝突を避けるためである。**session名は導出結果をそのまま使い、既存sessionと衝突した場合に連番などで回避しない。** 同じ安定IDからは常に同じ名前が出るという性質が、再起動後のResume(§3.3)の前提になる。

**復号できないtmux session名の行は、その行だけ飛ばして警告する — 確定(2026-11-09、Issue #638)。** 一覧全体を失敗にはしない。警告はアプリの`Logger`の公開ログに件数だけを出し、名前は記録しない。出すのはアプリのsession一覧の経路(`TmuxSessionProvisioner.sessionNames()`)だけで、Closeと登録解除の経路では出さない。

slugは`git worktree move`後に実際のディレクトリ名とずれ得る。管理ディレクトリ名は移動しても
作成時の名前のままだからである。可読性より決定性を優先した結果として受け入れる。

### 3.6 Close後のActive化 — 確定(2026-10-08)

`Close`でInactiveへ移したworktreeは、OverviewのProjectの見出しのActive化操作(現在の推奨、§13)から選んでActiveへ戻す。§3.2の
「既存Inactive worktreeの再利用は人が選択する」と同じ導線であり、Close専用の復帰画面は設けない。
到達不能のworktreeは§3.2のとおり選択不可で並ぶ。

## 4. tmuxモデル

### 4.1 確定仕様

- **セッション1つ = 1独立tmux session**とする。1つのworktreeとProject Rootに、複数のセッションとtmux sessionを持てる(§3.1、2026-11-01)。
- 1 worktree内ではtmux windowを増やす運用を基本にせず、1 window相当の作業空間をpane分割して使う。
- pane分割はtmuxに任せ、Terminalアプリ独自のpane engineは作らない。
- Terminalはpane構成、実行中process、対応Agent、Agent状態を読み取る。
- 操作主体はtmuxのままだが、Terminal UIから日常操作を呼び出せる。
- tmuxのキーバインドもそのまま利用可能にする。
- **アプリはユーザーの既定tmuxサーバを使う**。専用socket(`-L`)へ隔離しない。

既定サーバを使うのは、ユーザーが素のターミナルから`tmux attach -t <session>`で同じsessionへ入れることを保証するためである。アプリが観測する実体と、ユーザーが自分の端末で見る実体を一致させることがこの製品の前提であり、専用socketではユーザー側が毎回`-L`を要求される。

代償として、session名前空間をユーザー自身のsessionと共有する。衝突回避は§3.5の命名規則が担い、サーバ全体へ波及する設定(`-g`)は使わない(§4.2、§4.4)。

**開発中のUI確認の起動だけは専用socketを使う — 確定(2026-11-02)。** 開発中のエージェントのUI確認
(`scripts/verify-app-ui.sh`)で起動したアプリは、環境変数`AWT_TMUX_SOCKET_NAME`で渡された名前の専用socket
(`-L <名前>`)のtmux serverを使う。指定が無い起動は、上のとおり既定サーバを使う。UI確認のアプリが、ユーザーが
日常に使うアプリと同じsessionへattachし、セッションを閉じる操作でユーザーのsessionを終わらせるのを防ぐため
である(Issue #535)。製品としての既定は変えず、この例外は開発の手段に限る。値が不正なら既定サーバへ倒さず、
tmuxを使わない起動にする。隔離のつもりの起動がユーザーのsessionへ届くのを防ぐためである。

Terminal UIで提供する操作は最小限とする。

- 縦分割
- 横分割
- paneを閉じる
- paneの選択／移動
- pane zoom
- 各操作のショートカット

window/sessionの高度な管理、名前変更、並べ替え、swap-paneなどを網羅する完全GUIは作らない。

paneへのテキスト注入方式は**`load-buffer` + `paste-buffer -p`**とする(§9.2、§10で使う)。`send-keys -l`はbracketed pasteで括る手段を持たず、本文の改行がそのまま実行になるため使わない。

注入は「送信」であって「実行」ではない。本文の改行をEnterとして実行させる機能はTerminalに持たせず、実行するかどうかはユーザーの明示操作として分離する。方式に伴う制約は§9.2.1にまとめる。

#### アプリが既定serverに対して行うwrite操作

`App/Sources`と`AgentWorkflowTerminal/Sources`の実装にあるtmuxのargvと、`if-shell`へ渡す分岐のコマンド列を
一覧にする(2026-11-08時点)。接続先は通常起動では既定serverで、開発中のUI確認では上記の専用socketとなる。

| コマンド | 発行する型 | 目的・対象 |
|---|---|---|
| `new-session -d` | `TmuxSessionProvisioner` | アプリの環境でserverを起こすため、固定名`awt-bootstrap-server-do-not-use`の起動用sessionを作る |
| `kill-session` | `TmuxSessionProvisioner` | 起動用sessionを`-t =awt-bootstrap-server-do-not-use`の完全一致で後始末する |
| `attach-session` | `TmuxSessionProvisioner`がargvを組み、`GhosttyTerminalView`経由でrendererが実行 | 用意済みのsessionへclientを接続する。`-A`によるsession作成はしない |
| `new-session -d` | `TmuxSessionOperations.create` | §3.5の名前でセッション用のsessionを作る |
| `set-option` | `TmuxSessionOperations.create` | 作ったsessionの`history-limit`と`detach-on-destroy`、windowの`window-size`を設定する。`-g`は使わない |
| `new-window -d` / `kill-window` | `TmuxSessionOperations.create` | `history-limit`設定後にwindowを作り直し、最初のpaneにも履歴容量を適用する(§4.4) |
| `kill-session` | `TmuxSessionOperations.kill` / `cleanUp` | タブ終了やworktree Closeで対象sessionを完全一致の名前で終了し、作成・設定失敗時には作ったsessionをIDまたは完全一致の名前で後始末する |
| `set-option` | `TmuxSessionOperations.ensureDetachOnDestroy` / `ensureWindowSizeIfUnset` | Resume時に対象sessionの`detach-on-destroy`を入れ直し、current windowの`window-size`が未設定なら補う |
| `split-window` | `TmuxPaneOperations` | 対象paneを縦・横に分割する |
| `kill-pane` | `TmuxPaneOperations` | 対象paneを閉じる |
| `select-pane` / `select-window` | `TmuxPaneOperations` | paneや方向を選択し、別windowのpaneを選ぶときはwindowも切り替える |
| `resize-pane -Z` | `TmuxPaneOperations` | 対象paneをzoom・zoom解除する。`if-shell -F`の分岐内で、必要に応じて`select-pane`も行う |
| `set-option -p` / `set-option -p -u` | `TmuxPanePurposeWriter` | 対象paneのユーザーoption `@awt_purpose`を書き込み・解除する |
| `load-buffer` | `TmuxTextInjection` | 一時ファイルからUUID付きの専用bufferへ注入本文を読み込む |
| `paste-buffer -p -d` | `TmuxTextInjection` | 対象paneへbracketed pasteで本文を送り、使用したbufferを削除する |
| `delete-buffer` | `TmuxTextInjection` | 専用bufferを後始末する。また、送信を拒否した分岐では存在しない専用名の削除を試み、失敗を返す |
| `if-shell -F` | `TmuxPaneOperations` / `TmuxTextInjection` | zoom状態、paneの同一性、copy-mode・入力無効の条件判定と、上記write操作をserver側のコマンド列にまとめる |

起動用sessionの後始末は呼び出し元のキャンセルを継承せず、後始末が終わるまでプロセス共通のゲートを保持する。
削除成功、対象session不在、server停止・socket欠落は既存のsession操作の後始末と同じく許容する。
それ以外で削除できなければ、セッションの用意に成功した場合はタブを開いて警告し、用意にも失敗した場合は
元の原因と後始末の失敗を併記する。いずれも「手で`tmux kill-session -t '=awt-bootstrap-server-do-not-use'`を
実行してください」と案内する。

### 4.2 複数端末からの接続

同じtmux sessionをHost(メインPC)、作業PC、iPhone、iPad、Androidから同時に表示・操作できる(§20.7)。独自の`Take Control`や入力排他制御は設けない。

複数クライアントからの同時入力が起こり得ることを前提とし、誤操作防止は将来のUX課題として扱う。

複数クライアントが同時attachしているときのwindowサイズは**`smallest`**とし、**Terminalが自分の作ったwindowに対して設定する**。サーバ全体のglobal option(`-g`)としては設定せず、ユーザーが自分で作った他のsessionへ波及させない。

`window-size`はtmuxのwindow optionである。tmux 3.4の実測では、`set-option -t <session> window-size smallest`が効くのはそのsessionの**現在のwindowだけ**で、後から作ったwindowは`latest`のままだった。§4.1のとおり1 worktreeは1 window相当で運用するが、windowを増やした場合はそのたびに設定する必要がある。

Gate 1で3方式を実測した(137x39のクライアントと199x56のクライアントを同一sessionへ同時attach)。

| `window-size` | 実測した挙動 |
|---|---|
| `smallest` | 79x20。全クライアントで全内容が見える。大きい側に余白が出る |
| `latest`(tmuxの既定) | 操作するたびに79x20と199x55が入れ替わる |
| `largest` | 199x55。小さい側でははみ出し、右下が見えない |

iPhone/iPadとMacの同時attachで**全クライアントが全内容を見られるのは`smallest`だけ**であり、大きい側の余白は許容する。既定の`latest`は「小さい端末を1回触るとMac側がその場で縮む」挙動になるため採らない。

Clientが増えても`smallest`を維持する(現在の推奨、2026-11-10。§20.7)。

### 4.3 サポートするtmux版数

サポート下限は**tmux 3.4**とする。3.4以上であれば機能制限を設けない。

3.5未満ではZWJを含むgrapheme(`👨‍👩‍👧‍👦`など)の表示幅をtmuxが誤る。Gate 1の実測では14ケース中1件のみで、tmuxを介さないlibghostty単体は14/14正解であり、原因はtmux側にある。実害は「該当絵文字が2セル余分に見える」「ZWJを`status-right`へ置くと右端に消し残しが出る」という表示上のものに限られ、機能欠損は無い。tmuxは3.5以降でgrapheme対応が改善している。

したがって3.5未満は**警告を出すのみ**とし、動作の制限や接続の拒否は行わない。3.4を切り捨てないのは、既存のCLI出力パーサの挙動根拠がすべて3.4の実測であり、Ubuntu 24.04 LTSの標準パッケージも3.4であるためである。

Adapterは版数を検出する。版数を解釈できなかった場合は`Unknown`として保持し、**「サポート対象」にも「対象外」にも丸めない**(§12.3と同じ方針)。

**tmuxが見つからない場合 — 確定(2026-10-08)。** 探した場所と導入手順(例: `brew install tmux`)を表示し、
アプリからはインストールしない。設定でtmux実行ファイルのパスを上書きでき、既定の探索場所
(`/opt/homebrew/bin`／`/usr/local/bin`／`/usr/bin`)以外に置いたtmuxも使える。アプリはユーザーの既定
tmuxサーバを共有する(§4.1)ため、シェルと別のtmuxを拾うと版の違うクライアントが同じサーバへ接続する。
パスの上書きは、ユーザーのシェルと同じtmuxを確実に使わせる手段でもある。

**パスの上書きの与え方 — 確定(2026-11-03、Issue #586)。** 設定画面の「tmux」タブの入力欄に書き、UserDefaultsに保存する。
反映は次の起動からで、走行中のtmuxの呼び出し先は差し替えない(起動時に1度だけ解決し、Projectごとの状態が共有するため)。
入力欄を空にすると、既定の探索場所を探す状態に戻る。値は前後の空白を除いてそのまま使い、絶対パスだけを受け付ける
(`~`は展開しない)。**上書きが使えないとき(絶対パスでない・ディレクトリ・存在しないか実行できない)は既定の探索場所へ
落ちず、** 指定したパスと使えない理由を表示してtmuxを使わずに起動する。ユーザーが明示したtmuxと別の版が、黙って既定の
サーバへ接続するのを防ぐためである。見つからないときの表示には、探した場所を探した順に並べる。

### 4.4 スクロールバック履歴とメモリ予算

**履歴はアプリとtmuxサーバの2か所に載る。** どちらの上限もTerminalが製品既定として明示し、ユーザーの`~/.tmux.conf`やghostty設定任せにしない。セッションごとのtmux session(§4.1)を5〜10個以上同時に開く設計では、この既定値がそのままメモリ予算になるためである。

| 対象 | 製品既定 | 設定単位 |
|---|---|---|
| アプリ側scrollback | `scrollback-limit` = **10,000,000**(10MB) | surface単位 |
| tmuxサーバ側履歴 | `history-limit` = **10,000** | session生成時にsession単位で設定 |

`history-limit`はsession optionだが、**paneの履歴容量はpane生成時に確定する**。tmux 3.4の実測では、`new-session`のあとに`set-option`しても、そのsessionの最初のpaneは既定値(`2000`)のまま残り、以後に作ったpaneだけが新しい値になった。sessionを作ってから設定する素直な実装では、最初のpane —— つまり最も出力の多いAgent実装pane —— にだけ予算が効かない。Terminalは最初のpaneにも設定値が適用された状態でsessionを引き渡す。

どちらもアプリ設定から変更可能とする。tmux側は`window-size`(§4.2)と同じくsession単位で設定し、サーバ全体のglobal option(`-g`)としては設定しない。ユーザーが自分で作った他のsessionへ波及させないためである。

**アプリ側の製品既定の与え方 — 確定(2026-11-03、Issue #335)。** `scrollback-limit`の製品既定はアプリのコードがlibghosttyへ与え、libghosttyのコンパイル既定に頼らない(v1.3.1のコンパイル既定も10,000,000で、値が偶然一致しているだけであり、refを上げたときに黙って変わりうるため)。libghosttyのC APIには値を1つ設定する関数が無いので、製品既定を一時ファイルに書き出して`ghostty_config_load_file`で読み込む。読み込む順序は製品既定が先、§21.6のこのアプリ用の設定ファイルが後で、ユーザーはそのファイルで製品既定を上書きできる。ghostty本体向けの設定ファイルは読まない(§21.6)ので、別アプリの設定で黙って上書きされることは無い。製品既定を書き出せなければ、libghosttyの既定に頼った設定は作らず、端末の初期化の失敗(他の初期化の失敗と同じく、そのプロセスでは端末を表示できない)として扱う。

この方式で残る弱点は2つある。書き出した後の読み込みが失敗した場合(ファイルが消えた・開けない)、C APIは結果を返さずdiagnosticsも積まないので、検出できずにlibghosttyの既定で動く。また、ユーザーが設定ファイルに値を空にした`scrollback-limit =`を書くと、製品既定ではなくlibghosttyのコンパイル既定に戻る(ghosttyの設定構文で空の値は既定へ戻す意味を持つため)。`scrollback-limit`は`usize`で、v1.3.1の`ghostty_config_get`の対象外のため、実際に効いている値をアプリから読み戻して確かめることもできない(Issue #335)。

Gate 1のM4実測(`Spikes/gate1/README.md` §12.4〜§12.5)を根拠とする。

- **`scrollback-limit`(バイト)がほぼそのまま常駐メモリ増になる。** 既定の10MBで1 surfaceあたり最大+17MB、100MBにすると+103MB。上限に達すると頭から捨てられ、それ以上は増えない(上限として正しく機能している)。
- **tmuxの履歴メモリは`history-limit` × 行の桁数に比例する。** 174桁で1行あたり約2KB、`history-limit 10000`で1 paneあたり約25MB。**これはpane単位**であり、10タスク × 各数paneならtmuxサーバだけで数百MBに達しうる。
- アプリのメモリだけを見ていると全体像を見誤る。両方を製品として押さえる理由がこれである。

## 5. Agent Terminal中心UI

### 5.1 通常状態

通常はAgent Terminalを中心に、左にOverviewを既定で表示する(§13)。Viewer Drawerは必要時だけ開く。

```text
┌──────────────────┬───────────────────────────┐
│ Overview         │                           │
│ Project A        │      tmux / Agent TUI     │
│   › payment      │                           │
│     ? メイン     │ > Implementing...         │
└──────────────────┴───────────────────────────┘
```

これは「Terminal中心」よりも厳密には**Agent Terminal中心**である。通常のshell、vim、dev serverなども同じTerminalとして自然に利用できる。

### 5.2 paneとAgent表示

- pane上には`Claude · Working`、`Codex · Needs Attention`、`zsh`など最小限の情報を表示する。
- 必要なときだけ、そのworktree内のAgent一覧を開ける。
- Agentが存在しないpaneも通常のTerminalとして扱う。
- Agentがいないworktreeの代表状態は`Idle`とする。`npm`やvimなど非Agent processをworktree代表状態へ昇格させない。

### 5.3 セッションの表示

**タブ列を表示しない — 確定(2026-11-08、Issue #672)。** UIの呼称を「セッション」に統一し、今端末に出しているものは「表示中のセッション」と呼ぶ。切り替えはOverviewの行を選んで行う(§13)。

**Agentが公開したbranch名の表示と、Agentが作業中のworktreeへの追従は行わない — 確定(2026-11-09、Issue #679／#681の決定を取り下げ)。** 2026-11-08のこの2つの決定は、AgentがProject Rootのセッションの中でworktreeへ移動する使い方を前提にしていた。worktreeのセッションへ作業を渡す流れを確定した(§3.1)ので、Agentは最初からworktreeのセッションで動き、追いかける必要がなくなった。Overviewのセッションの行にbranch名は出さず、Code／Diff／EvidenceとDiffコメントはセッションのディレクトリを対象とする。Agentが自分のセッションの中で移動したとき(§3.1)は、表示とViewerの対象はそのセッションのディレクトリのままとする。Claude Codeの`cd`は`claude`本体と`pane_current_path`に現れない(計測2026-11-08、Claude Code 2.1.319)ので、アプリはこの移動を観測しない。Diffの比較元などGit閲覧に必要なbranchの表記は別とする。

**見出しの名前 — 現在の推奨(2026-11-08)。** worktreeのセッションは作業ツリーのディレクトリ名とする。同じディレクトリの2つ目以降は既存の連番(`名前 2`)を使う。Diffの「対象」の表示名も同じにする。Project Rootという見出しは出さず、そのセッションはProjectの見出しの直下に置く — 確定(2026-11-08、Issue #680)。

**状態表示の原則 — 確定(2026-10-08)。** セッションとOverview(§13)の状態表示は、SF Symbolsの固定
セットを使い、状態ごとに形を変える。色は補助であり、色だけで状態を区別させない。accessibility labelは
状態名をそのまま使う。`Unknown`には専用の形を与え、他の状態の形を流用しない(§12.3)。paneの応答終了と
タスク完了(§12.7)も別の形にする。

**状態と記号・色の対応表 — 確定(2026-10-08、Issue #189)。** セッションの代表状態とOverviewの各paneに
同じ表を使う。

| 表示 | SF Symbol | 色 | accessibility label |
|---|---|---|---|
| `Working` | `ellipsis.circle.fill` | 青(accent) | Working |
| `Question` | `questionmark.bubble.fill` | 橙 | Question |
| `Permission` | `hand.raised.fill` | 橙 | Permission |
| `Error` | `exclamationmark.octagon.fill` | 赤 | Error |
| 応答終了(`Completed`) | `checkmark.circle` | 緑 | 応答終了 |
| 要対応(種別不明) | `exclamationmark.bubble.fill` | 橙 | 要対応 (種別不明) |
| `Idle` | `pause.circle` | 灰 | Idle |
| `Unknown` | `circle.dashed` | 灰 | Unknown |
| タスク完了(状態とは別の列) | `checkmark.seal.fill` | 緑 | タスク完了 |

- 要対応(種別不明)は、`Unknown`のうち大分類がNeeds Attentionのもの(§12.4.3。adapterが「人間の対応が
  要る」とだけ判定でき、`Question`／`Permission`／`Error`のどれかは決められない状態)。注意の要らない
  `Unknown`と同じ形にすると見落とされるため、別の形にする。
- 同じ色の状態どうしも形は必ず変える。色だけで区別させない原則による。
- `Completed`の表示名は「応答終了」とする。paneの応答が終わったことであって、タスク完了(§12.7)では
  ないため。
- 到達不能・観測失敗のセッションは、状態の記号を流用せず`exclamationmark.triangle`と文言で示す(§12.3)。

**引き渡し済みの印 — 現在の推奨(2026-11-11、Issue #828)。** 上の対応表(確定)の例外として、`hostctl worktree open`でworktreeへ作業を渡し終えたpane(通常はProject RootのAgentのpane。§3.1)は、状態が`Completed`か`Idle`のときだけ、状態の記号の代わりに`arrowshape.turn.up.right.circle`(灰、accessibility label「引き渡し済み」)を出す。レビュー待ちの応答終了と、役目を終えた窓口を見分けるためである。`Question`／`Permission`／`Error`／要対応(種別不明)は隠さず、その状態の記号を出す。`AgentState`の語彙(§12.2)は増やさず、通知(§11.2)も変えない。

**マージ済みの印 — 現在の推奨(2026-11-11、Issue #879)。** worktreeのセッションの見出しは、そのworktreeの
branchが既定branchへマージ済み(§3.4の判定)なら、タイトルの右に`arrow.triangle.merge`と文言「マージ済み」を
小さく(`.caption`、`secondary`の色)並べる。どのworktreeをCloseしてよいかを、Overviewを見るだけで分かる
ようにするためである。ancestor判定とsquash mergeの検出で印を分けない。見出しのaccessibility labelは
「<タイトル> マージ済み」とする。

- 判定不能・未マージ・detached HEAD(branchが無い)では印を出さない。先端が既定branchのfirst-parentの列の上にあるbranch(作っただけでcommitの無いものなど)と、fast-forwardでmergeしたbranchにも出さない(§3.4)。commitの無いbranchでも、列の外のcommitから作ったものと、foxtrot mergeを取り込んだ後のものには出る(§3.4、受け入れる制約)。印が無いことは「マージ済みと確かめられて
  いない」という意味で、未マージを主張しない。判定不能に専用の印を出さないのは、Closeを開けば検査の結果と
  理由が出る(§3.4)うえ、判定不能は既定branchを特定できないProjectで全worktreeに並びうるためである。
- 同じworktreeの複数のセッションの見出しには、どれにも同じ印を出す。Project Rootには見出しが無い(上記)ので
  出さない。
- 印の新しさはローカルの既定branchのrefに依存し、アプリはGitHubに問い合わせない(§3.4)。既定branchが同じ
  ファイルを変更していると、squash mergeを検出できず印が出ない(Issue #360)。

**作業概要の右クリック一覧の廃止 — 現在の推奨(2026-11-08、Issue #672)。** 2026-11-01に確定し、2026-11-02(Issue #438)に細部を推奨した全セッションの作業概要一覧は、Overviewと重複するため廃止する。目的と状態の一覧および切り替えはOverviewで行う。

### 5.4 キーボードショートカットの原則 — 確定(2026-10-08)

⌘修飾のショートカットはアプリが使い、tmuxのprefixと端末への打鍵(⌘を伴わないキー)にはアプリの操作を
割り当てない。Agent Terminalが操作の中心であり、端末へ届くはずの打鍵をアプリが横取りしないためである。

**例外: セッションの切り替えの⌃Tab／⌃⇧Tab — 確定(2026-11-03)。** ⌃Tabで次のセッションへ、⌃⇧Tabで前のセッションへ
切り替える操作だけは、⌘を伴わないがアプリが使う(メニュー項目に割り当て、端末より先に処理する)。QA(2026-10-31)で
要望があり(Issue #410)、使い慣れた打鍵でセッションを移れることを優先した。代償として、端末と
tmuxは⌃Tab／⌃⇧Tabを受け取れない。これ以外の⌘を伴わないキーには、引き続きアプリの操作を割り当てない。

**既定のショートカット — 確定(2026-11-08、Issue #623。セッション移動は2026-11-09にIssue #758で変更)。**

| 操作 | 既定 |
| --- | --- |
| 前／次のProjectへ移動 | ⌘⌥↑／⌘⌥↓ |
| 前／次のセッションへ移動 | ⌘↑／⌘↓ |
| 表示中のセッションのProjectをOverviewで閉じる／開く | ⌘←／⌘→(§13) |
| Overviewの開閉 | ⌘⇧O(§13) |
| Code Viewerの開閉 | ⌘⇧C(§6.1) |
| Diff Viewerの開閉 | ⌘⇧D(§6.1) |
| Evidence Viewerの開閉 | ⌘⇧E(§6.1。Evidenceは今のアプリに無いので未実装、§14) |
| 表示中のセッションと同じディレクトリでAgentも起動する新規セッション | ⌘⇧N(§3.1。2026-11-12、Issue #1002) |

- いずれも⌘修飾なので、上の原則の範囲に収まる(新しい例外ではない)。ユーザーは当初Project移動とセッション移動に
  ⇧⌥矢印を求めたが、⌘を伴わないため端末とtmuxが⇧⌥矢印を受け取れなくなる。⌘⇧矢印も検討したが、入力欄
  (Diffのコメント欄、Overviewの目的欄など)の行頭・行末・文頭・文末までの範囲選択と重なるので採らなかった。
- セッション移動は、当初の⌘⌥←／⌘⌥→から2026-11-09に⌘↑／⌘↓へ変更した。ユーザーが設定画面でこの割り当てに変えて
  使っていたためである。⌘↑／⌘↓は入力欄で文頭・文末へカーソルを移す標準の操作と同じキーだが、重なることを受け入れる。
- Projectを閉じる／開く⌘←／⌘→は、2026-11-12にユーザーの決定で足した(Issue #1000)。メニューが端末と入力欄より先に
  受け取るので、端末と入力欄(Diffのコメント欄、Overviewの目的欄など)で行頭・行末へ移る打鍵としては使えなくなる。
  ⌘↑／⌘↓と同じく、重なることを受け入れる。
  この既定を足す前に⌘←／⌘→を別の操作へ割り当てていた変更は、読み込むときに重なりとして破棄して既定へ戻す。
  戻した既定がさらに別の変更と重なれば、それも連鎖して既定へ戻る(例: Project移動を⌘↑／⌘↓、セッション移動を⌘←／⌘→に
  入れ替えていた場合は4件とも戻る)。これを限界として受け入れる。
- 各操作はメニュー項目として置き、ショートカットはそのメニュー項目に割り当てる(⌘⇧O・⌃Tabと同じ形)。
- Project移動は§13のProjectの順(ユーザーが設定画面で並べ替えた順。2026-11-13に登録順から改めた)で行う。セッション移動は⌃Tab／⌃⇧Tabと同じ経路を使う。固定の順の細部は下記の現在の推奨とする。
- ショートカットで移動したときも、マウスで選んだときと同じ選択の経路を通し、画面上の選択を移動先に合わせる。
  表示中のセッションと端末へのキーボードフォーカスを移動先に合わせる。Overviewの行の選択・スクロールも
  移動先に合わせる。

**ツールバーのProjectメニューは置かない — 確定(2026-11-09)。** Projectの切り替えと操作はOverviewに集約したので不要である。到達できないProjectはOverviewで操作できないため、登録解除は設定画面(⌘,)で行う。

**ショートカットの変更 — 確定(2026-11-08、Issue #624)。** 上の操作と下の⌘Spaceの割り当ては、アプリの設定画面
(⌘,)で変更でき、既定へ戻せる。変更は再起動後も引き継ぐ。macOSのシステム設定のアプリのショートカット(メニュー
項目の名前で変える)に任せるだけにはしない。
どのアプリからでも効く⌘Spaceの割り当ては、キーコードで登録するので、⇧を押さずに打てるキーに限る(現在の推奨、2026-11-09)。

**どのアプリからでも前面に出す⌘Space — 確定(2026-11-08、Issue #625)。** ⌘Spaceは、他のアプリが前面に
あっても受け取るシステム全体のホットキーとし、このアプリのメインwindowを前面に出してkey windowにし、表示中の
セッションの端末にキーボードフォーカスを渡す。上の原則はアプリが前面にあるときの打鍵の取り合いについてのもので、
これはその外にある。⌘SpaceはmacOSの既定でSpotlightに割り当てられているが、ユーザーはSpotlightの割り当てを
解除している。登録の手段と、アクセシビリティなどの権限が要るかは実装時に実測で確かめる。

**⌘Spaceの切り替えと表示先 — 確定(2026-11-09、Issue #625)。** メインwindowが今いる仮想デスクトップで前面にあるときに⌘Spaceを押すと、アプリを隠して直前のアプリへ戻す。それ以外のときは前面に出す。別の仮想デスクトップにあるメインwindowは、そのデスクトップへ移動せず、今いる仮想デスクトップへ移して表示する。移すのは⌘Spaceのときだけで、⌘TabやDockでの切り替えの動きは変えない。全画面のwindowは他のデスクトップへ移せないので、そのデスクトップへ移動する。ウィンドウが複数あるときの対象は§5.5(現在の推奨)による。隠すのはアプリ単位(`NSApp.hide`)なので、隠した後に出すと、隠す前の状態にすべて戻る(確定、2026-12-16、§5.5、Issue #1041)。

**移動順 — 現在の推奨(2026-11-08、2026-11-09にIssue #760で改定)。** ⌃Tab／⌃⇧Tabは次／前、⌘↑／⌘↓は前／次のセッションへ、Projectをまたいで移動する。移動するのは最後に使ったウィンドウの中だけとする(2026-12-08、§5.5)。順は、そのウィンドウの到達できるProjectを§13のProjectの順(確定、2026-11-13)に並べ、各Projectのセッションを§13の固定の順でつないだ一列とする。Overviewで閉じたProjectのセッションも含める。別のProjectのセッションへ移るときはProjectも切り替える。

**両端での循環 — 現在の推奨(2026-11-08)。** Project移動とセッション移動は、⌃Tab／⌃⇧Tabと同じく両端で反対の端へ
循環させる。セッション移動の両端は、そのウィンドウの最後のProjectの最後のセッションと最初のProjectの最初のセッションである。ユーザーの確認を待っている(§25)。

**設定画面のショートカットに⌘を伴わないキーは割り当てられない — 確定(2026-11-09)。** 端末とtmuxへの打鍵を横取りするためである。⌃Tab／⌃⇧Tabは上記のとおり例外であり、設定画面の変更の対象にしない。

**予約の組と重複の拒否 — 現在の推奨(2026-11-09、Issue #624)。** ⌘W／⌘,／⌘Qはアプリの固定操作、⌘C／⌘V／⌘X／⌘A／⌘Z／⌘⇧Zは編集の標準操作として予約し、設定画面での割り当てを拒否する。別の操作と同じキーと修飾キーの組も拒否し、拒否したときは元の割り当てを保持する。`.character`はASCIIの表示文字(U+0021〜U+007E)だけを許し、非ASCIIのキーは割り当てられない。

### 5.5 ウィンドウ — 確定(2026-12-08、Issue #1032)

Projectを単位に、別のウィンドウへ切り出し、既存のウィンドウへ結合できる。2026-11-09の「メインwindowは1枚」を
改める。Hostのアプリのローカルの動作だけを対象とし、Clientと`hostctl`にはウィンドウの分け方を渡さない。

- 登録済みのProjectは、常にちょうど1つのウィンドウに属する。同じtmux sessionへ2つのclientがattachすると、
  `window-size smallest`(§4.2)により小さい方に合わせて表示が縮むためである。
- 各ウィンドウの仕様は同じで、主従は無い。どのウィンドウにもOverview・端末・Viewer Drawerがあり、選択中の
  1 Projectのセッションを表示する。
- 操作はOverviewのProjectの見出しの右クリックに置く。
- 各ウィンドウのOverviewには、そのウィンドウのProjectだけを出す。分けている間は全Projectを1つのOverviewで
  見渡せないことを受け入れる。通知(§11.2)は引き続き全Projectを対象とする。
- ウィンドウを閉じたら、中のProjectは残りのウィンドウのうち最後に使ったものへ戻す。一覧から消えて判断待ちを
  見落とすのを防ぐためである。tmux sessionは終了しない。最後の1枚を閉じるとアプリが終了する。
- ウィンドウの分け方と位置は、再起動後も復元する。

§1.2の「別窓は設けない」はCode・Diff・Evidenceの表示先についての決定で、変えない。

**ウィンドウの細部 — 現在の推奨(2026-12-08、Issue #1032)。**

- 項目の名前は「新規ウィンドウに切り出す」と「既存のウィンドウに結合」とする。結合はサブメニューで相手を選ぶ。
  どちらも右クリックしたProjectだけを移し、空になった元のウィンドウは閉じる。同じウィンドウに到達できるProjectが
  ほかに無ければ切り出しを、ほかにウィンドウが無ければ結合を無効にする。
- ウィンドウの名前は、中の到達できるProjectの名前を「、」でつないだものとする。伏せたProject(§13)は伏せた名前で
  出す。
- Projectを移すときは、元のウィンドウの端末をdetachしてから移動先でattachする。sessionとAgentは動き続ける。
- メニューとショートカット(§5.4)は最後に使ったウィンドウに効き、Project移動とセッション移動はその中だけで循環する。
- Overviewのサイドバーの開閉と幅はウィンドウごとに持つ。新しいウィンドウは元のウィンドウの値から始める。
- Projectの追加は、`+`を押したウィンドウに入れる。登録済みなら、そのProjectのウィンドウを前面に出す。登録解除の
  確認はそのProjectのウィンドウにだけ出し、登録解除で空になったウィンドウは閉じる(最後の1枚を除く)。
- ⌘Space(§5.4)は最後に使ったウィンドウを出す。Projectのウィンドウが今いる仮想デスクトップで前面にあれば、アプリごと
  隠す。隠すのはアプリ単位なので、隠した後に出すと、隠す前の状態(ほかのアプリの裏にあったウィンドウを含む)にすべて
  戻る。「最後に使ったウィンドウを出す」は、隠していない状態から出すときの話である。この往復の扱いは確定とする
  (2026-12-16、Issue #1041)。`NSApp.hide`／unhideはアプリ単位で働き、出し方をどう変えても隠したウィンドウはすべて
  戻る(#1039のプローブ、macOS 27.0.1。unhideを呼ばずに`makeKeyAndOrderFront`と`activate`で出しても同じ)。守るには
  前面のウィンドウだけを`orderOut`する隠し方が要り、⌘TabやDockでの振る舞いも変わるので採らない。
- 通知を押すと対象のProjectのウィンドウを前面に出す。まとめ通知は、判断待ちのあるProjectのウィンドウを開く。
- アプリ全体の警告は全ウィンドウに出し、1か所で閉じれば全部消える。
- 到達できるProjectが1つも無いウィンドウは起動時に開かず、所属は保つ。すべてがそうなら1枚だけ開く。
- 閉じたウィンドウのProjectの戻し先は、到達できるProjectのあるウィンドウから選ぶ。画面に出ていないウィンドウへ戻すと、
  Projectが見えなくなるためである。
- 切り出したウィンドウは、元のウィンドウと同じ大きさで、少しずらした位置に開く。
- 端末が送るタイトル(OSC 0／2)は、ウィンドウの名前に使わない。伏せたProjectの名前がWindowメニューに出うるためである。

## 6. Viewer Drawer

### 6.1 確定仕様

Code、Diff、Evidenceは常設せず、必要時にViewer Drawerとして開く。

```text
┌──────────────────────┬──────────────────┐
│                      │ Diff             │
│ Agent / tmux         │                  │
│                      │ User.php         │
│                      │ + ...            │
└──────────────────────┴──────────────────┘
```

- macOSのアプリ(HostとClient)ではDrawerを端末の右にだけ置く。iPadの配置は§20.6で扱う。
- **Drawerは常にAgent領域を縮めて並べて表示する。Agent上へのOverlayと、ViewerだけのFullscreen表示は設けない — 確定(2026-11-01、Issue #430)。** それまでの「必要ならOverlayに切り替えられる」「ViewerだけをFullscreen表示できる」「閉じた時点がOverlayなら次回もOverlayで開く」を撤回する。QAで、表示方法は並べて表示だけでよいとユーザーが判断した。
- **Drawerの中身(Code／Diff)の並びは、CodeとDiffで別々に「左右」か「上下」から選べる — 確定(2026-11-01、Issue #430)。** Codeはファイル一覧と本文、Diffはファイル一覧・差分・コメントの並びである。既定はCodeが「左右」、Diffが「上下」。Diffの幅による自動の切り替え(#420)はやめ、選んだ並びに固定する。選んだ並びは、Drawerの開閉、CodeとDiffの切り替え、アプリの再起動をまたいで保つ。「上下」のときは区切りをドラッグして高さを変えられる。これは1つの中身の内部の並びであり、下の「Drawer内部を分割しない」(別の中身を並べない)とは別の話である。
- **選んだ並びが収まる幅を、Drawerの最小幅にする — 確定(2026-11-01、Issue #430)。** 「左右」を選んでいる間は、Drawerをその並びの最小幅より狭められず、代わりに端末が狭くなる。「上下」なら最小幅は従来のまま(240pt)。自動の切り替えをやめても、狭いDrawerで中身がはみ出さないためである。
- スマートフォン(iPhone、Android)では基本的にFullscreen sheetとして表示する(モバイルクライアントの話であり、上のFullscreen表示の撤回はmacOSのアプリについてのもの。§20.6)。
- Drawerは常に1ペインとし、Drawer内部を分割しない(2026-10-31 決定。それまでの「最大2分割」を廃止)。
- Code／Diff／Evidenceのうち別の内容を開くと、開いているペインを置き換える。
- **Viewerを開閉するショートカット(⌘⇧C／⌘⇧D／⌘⇧E、§5.4)の動き — 確定(2026-11-08、Issue #623)。**
  同じ種類が開いていれば閉じ、別の種類が開いていれば置き換え、閉じていれば開く。
- **Drawerは、開いたセッションのディレクトリ(Project Rootか、そのworktree)だけを対象にする — 確定(2026-11-20、
  Issue #1027)。** あるworktreeのセッションで開いたDrawerは、同じProjectのほかのworktreeやProject Rootの
  セッションへ切り替えている間は出さず、元のディレクトリのセッションへ戻ると同じ中身(Code／Diff)で開いている。
  切り替え先で何も開いていなければ、そこでは閉じている。それまではDrawerの開閉と中身の種類をProjectに1つだけ
  持ち、中身の対象だけを表示中のセッションのworktreeから取っていたため、worktree Aで開いたDiffが、Bへ切り替えると
  BのDiffとして開いたまま出ていた(ユーザーの報告)。
- Drawerの状態の細部 — 現在の推奨(2026-11-20、Issue #1027)。同じディレクトリの複数のセッション(§3.1)は1つの
  Drawerの状態を共有する(ユーザーが対象とした単位はworktreeである)。上のショートカットとメニューの「Code Viewer」
  「Diff Viewer」は、表示中のセッションのディレクトリのDrawerだけを開閉する。CodeとDiffの並び(上記)とDrawerの
  幅は、ディレクトリごとに分けず全体で共通のままにする。Closeや登録解除でworktreeが消えたら、そのworktreeの
  Drawerの状態も捨てる。
- Viewer側に多分割レイアウトは持たせない。

### 6.2 Terminal出力からの遷移

Terminal出力で確実に認識できる対象をリンク化する。

| 対象 | 動作 |
|---|---|
| ファイルパス、行番号 | Code Viewerの該当位置を直接開く |
| URL | OSの外部ブラウザで開く |
| commit hash | Commit Diffを開く |

Agent固有の出力形式を深く解析せず、汎用的かつ誤判定の少ない対象だけをリンク化する。曖昧な文字列はリンクにしない。

PR、Issue、テスト結果、エラーをすべて専用UIへ変換する構造化出力パーサーは対象外とする。

## 7. File BrowserとCode Viewer

### 7.1 File Browser

現在のworktreeに存在する全ファイルを表示する。Git trackedだけには限定しない。

- trackedファイルは通常表示
- untracked／ignoredファイルはグレー等で区別
- modified／added／deleted等のGit状態を表示
- `node_modules`、`vendor`、build成果物、ログもアクセス可能
- 巨大ディレクトリの性能を守るため、ディレクトリはlazy loadする
- trackedファイルのGit状態はindex側とworktree側を分け、gitが返す状態を損失なく保持する。単一badgeではworktree側を優先し、worktree側が変更なしの場合だけindex側を表示する
- gitはディレクトリを追跡しないため、untracked／ignoredのdirectory entryに一致しないディレクトリはGit状態なしとする。配下の状態はディレクトリへ集約しない
- worktree root直下の`.git`は列挙しない。gitの内部保管庫であり作業ツリーのファイルではない（worktreeでは`.git`はディレクトリではなくファイル）。深い階層の`.git`という名前のユーザーファイルは隠さない
- サブモジュール配下はGit状態なしとする。`git status`はサブモジュールの中身を一切報告しないため、変更なしと主張できない（§12.3）。サブモジュールの所在はindexが正本なので`ls-files`のgitlinkから得る

### 7.2 大容量／バイナリファイル

- バイナリまたは大容量ファイルは、クリック直後に本文を展開しない。
- サイズ、行数、バイナリ判定を示し、`Open anyway`の確認を出す。
- 警告対象となるサイズ／行数は設定可能にする。
- デフォルト閾値は1 MiB／50,000行とする。バイナリは先頭8 KiBにNULバイトが1つでもあれば該当する。
- `Open anyway`を通しても先頭からの絶対上限までしか読まない。デフォルトは16 MiBとし、警告閾値と同じく設定可能にする。
- 絶対上限で打ち切った場合は、打ち切ったことを表示する。全文を表示していると誤認させない（§12.3）。
- バイナリは`Open anyway`を通しても本文を表示しない。v1でhexビューアは作らない。
- 先頭8 KiBにNULバイトが無く、読んだ範囲がUTF-8として正しくないファイルは、バイナリとは区別して「UTF-8で復号できない」ファイルとする — 現在の推奨(2026-11-12、Issue #247)。
  - サイズ・行数にかかわらず`Open anyway`の確認を出し、理由は「UTF-8で復号できない」と示す。バイナリとは書かない(§12.3)。
  - `Open anyway`を通すと、不正なバイトをU+FFFD(�)に置き換えた本文を表示する。置き換えたことは確認の理由として本文の上に示す。
  - 文字コードは推定しない(Shift_JIS・EUC-JP・Latin-1なども置換文字を含む表示になる)。tracked fileのDiffも同じ置き換えで表示している。
  - 警告閾値を超えて本文を読む前は、UTF-8として正しいかが分からないので、サイズ超過の確認だけを出す。`Open anyway`の後に「UTF-8で復号できない」が加わる。
  - 絶対上限で打ち切った末尾の不完全なUTF-8の列は、置き換えずに落とす。
  - untrackedのファイルのDiffは、置き換えた本文で全行追加として示す。

### 7.3 Code Viewer

- 基本はread-only。
- 編集は外部エディタ、vim、Agentなどに任せる。
- ファイル変更を検知したら表示内容を自動更新する。
- 行または行範囲を選択し、コメントまたは`Ask Agent`を実行できる。
- ファイル単位のGit履歴を表示できる。
- 過去commit時点のコード／Diffを表示できる。
- blameを表示できる。
- 履歴上のコードを選択して`Ask Agent`へ渡せる。

軽量なsyntax highlightingは必要だが、v1でEditor engineやLSPを作ることはしない。

**`.html`／`.md`をOSの既定アプリで開く — 確定(2026-11-01、Issue #434)。**

- Code Viewerで開いている`.html`／`.md`ファイルと、Diffに出ている`.html`／`.md`ファイルを、
  OSの既定アプリで開く導線を設ける(`NSWorkspace.shared.open`)。`.html`は既定のブラウザ、`.md`は
  既定のアプリで開く。それ以外の拡張子には出さない。
- 渡すのは作業ツリーにある今のファイルとする。Code Viewerの履歴で選んだ過去commitの版や、
  Diffの比較元側の版は実ファイルが無いため対象外とする。Diffから開くときも、差分のどちらかの側では
  なく作業ツリーの今のファイルを開く。作業ツリーに無い(削除・rename済み)、既定アプリが無いなどで
  開けなかったときは、黙って失敗せずに理由を表示する。
- アプリ内の別windowやアプリ内レンダリング(Markdownプレビュー、Web Preview)は作らない(§1.2、§18)。
- Hostのアプリに設ける。モバイルクライアントには設けない(2026-11-01の「iOSクライアントには設けない」をモバイル全体に当てはめる)。作業PCのClient(§20.5)に設けるか — 設けるならファイルの中身を`hostctl`で取り寄せて作業PCの既定アプリへ渡すことになる — は未確定とする(§25)。2026-11-01の確定は「Mac専用」だったが、そのときMacはHostだけだった。

**履歴・過去commit・blameの実装上の決定 — 現在の推奨(Issue #183)。**

- 履歴はHEADから辿り、renameを追う(`git log --follow`)。1回に200件を読み、続きは「さらに読む」で
  件数を200件ずつ広げて先頭から読み直す。`--skip`で続きを取らないのは、`--follow`がrenameを
  そのcommitを出力するときに検出するため、renameのcommitを読み飛ばすとそれより前の履歴が
  1件も出ないからである(git 2.50.1／2.55.0で実測)。
- `--follow`は1本のパスを線形に追い、renameのcommitを辿った時点で追うパスを旧名へ切り替える。
  そのため、renameより前に分岐したside branchで旧名のファイルを変えたcommitは、renameのcommitより
  先に辿られる(日時が新しい)と一覧に出ず、mergeの第1親との差分としてだけ現れる。renameより先に
  辿られなければ一覧に出る(git 2.50.1／2.55.0で実測)。
- merge commitは履歴に1回だけ出し、そのDiffは第1親との差分とする。表示で第1親との差分である
  ことと親の数を示す。root commitは空のtreeとの差分とする。Commit Diff(§9.1.2)がmerge commitを
  拒否するのとは扱いが異なる。
- 過去commit時点のコードには§7.2と同じ判定(警告閾値・`Open anyway`・バイナリ)を適用する。
  ただし絶対上限(16 MiB)を超える過去版は本文を取得せず、先頭だけの表示もしない。gitの出力を
  受け取る実行層が出力上限で打ち切らずに失敗することによる、現在のファイルとの差である。
- 不正なUTF-8を含む過去版も、現在のファイルと同じく「UTF-8で復号できない」ファイルとして扱う(§7.2)。
  ただし実行層は不正なバイトをU+FFFDに置き換えた文字列しか返さず、元のバイトの位置が分からない。
  置き換えで位置は後ろへしかずれないので、置き換え後の位置、置き換えの数、全体の伸び(gitが返したblobの
  サイズとの差)から、最初のNULバイトが先頭8 KiBにあるかを決める。決められない場合はバイナリとして扱う。
  内容がblobのIDと一致せず、U+FFFDを含まない場合と、元より短い場合も、置き換えでは説明できないので
  バイナリとして扱う — 現在の推奨(2026-11-12、Issue #247)。
- blameはworking treeの内容に対して取り、未commitの行を「未commit」と区別して示す。§7.2で本文を
  そのまま展開しないファイル(バイナリ、UTF-8で復号できないもの、警告閾値を超えるもの。`Open anyway`で開いたものを含む)
  にはblameを出さない。blameは非同期に実行し、取り消せる。
- 失敗時はgitのstderrをそのまま表示する。

## 8. 検索

### 8.1 確定仕様

- ファイル名検索と全文検索を提供する。
- 検索専用DBやworktree別indexは必須としない。
- 検索範囲は常に現在のworktree内だけとする。
- 複数worktreeを横断する検索は提供しない。
- 検索結果から該当ファイル／行を開ける。
- 複数の検索結果を選んでAgentへまとめて渡す機能は提供しない — 対象外(2026-11-12、ユーザー決定、Issue #195)。それまで確定としていた「複数検索結果を選択し、ファイル、行番号、コード断片をfresh Agentへまとめて渡せる」を撤回した。送信先(fresh Agentを起こすpane)を決めるには§10の相談用paneの設計が先に要るが、ユーザーがこの機能を不要と判断した。検索結果から該当ファイル／行を開く機能は変えない。

### 8.2 現在の推奨

全文検索はripgrep CLIをworktree rootで実行する。インデックス更新や削除時cleanupが不要であり、Git ignoreを尊重した検索と全ファイル検索を切り替えやすい。

次は**既定値**であり、設定可能なものとして扱う。確定仕様(§8.1)ではない。

| 項目 | 既定値 |
| --- | --- |
| scope UI | `gitignore を尊重`(ripgrepの既定動作)と`全ファイル`(`--no-ignore --hidden --glob '!.git'`)の2つ。`全ファイル`でも`.git`は常に除く。当初案の"Current directory"は採らない |
| 検索開始 | 明示実行(Enterまたは実行ボタン)のみ |
| debounce | 入れない。入力ごとの自動実行をしないため不要。実行中の再実行は前回をキャンセルする |
| 最大結果数 | 全体1,000件、1ファイルあたり100件。どちらで打ち切ったかを区別して結果に出す(§12.3) |
| 1行の表示幅 | 500文字。超えた行は切り、切ったことを結果に出す |
| 大文字小文字 | smart case(`-S`) |
| 正規表現 | 既定OFF(`--fixed-strings`)。UIで切り替えられる |
| バイナリ | ripgrepの既定に従いスキップする |
| symbolic link | 辿らない(ripgrepの既定。`-L`を付けない) |
| ファイル名検索 | `rg --files`の出力に対する、大文字小文字を無視した部分一致。scopeは全文検索と共有する |

ripgrepの`--max-columns` / `--max-columns-preview`は人間向けprinter専用のoptionであり、`--json`出力には効かない(ripgrep 15.2.0で実測)。表示幅の上限は出力を読む側で適用する。

ripgrepの`--json`は`--max-count`に達したことを出力しない。上限に達したファイルの`matched_lines`は上限値と一致するだけで、ちょうどその件数しか一致が無いファイルと区別できず、終了コードも0になる。打ち切りを推測ではなく確定させるため、`--max-count`には利用者へ見せる上限に1を足した値を渡し、上限+1件目が来たファイルを打ち切りと判定する。

`.git`の除外globに末尾スラッシュを付けない。`!.git/`はディレクトリにしかマッチせず、git worktreeの`.git`は`gitdir:`を書いた正規ファイルなので素通りする(ripgrep 15.2.0で実測)。「1タスク = 1 worktree」(§2.1)が確定仕様である以上、そちらが通常の実行環境になる。`!.git`は通常リポジトリの`.git/`配下も、worktreeの`.git`ファイルも両方除ける。

1実行あたりの出力上限は64 MiBとする。`--json`の1一致は実測で平均483バイトなので、汎用の実行層が既定とする8 MiBは約1.7万一致で尽き、1文字クエリが実際に超える。超過時は部分出力ごと捨てるため、1,000件上限が効くべき「一致が多すぎる」場面で0件になってしまう。64 MiBでも足りない木は実在するので、その場合は「結果が多すぎる」というエラーで返す。

検索は明示実行のみで、実行中の再実行は前回をキャンセルする。キャンセルは実際のripgrepプロセスの終了まで届かなければならない。`Task.detached`は新しいrootになりキャンセルを継承しないため使わない。

ripgrepが未導入の場合は検索だけが使えず、他の機能は動く。実行ファイルは`/opt/homebrew/bin/rg`、`/usr/local/bin/rg`、`/usr/bin/rg`の順に探す。

## 9. Diff Viewerとレビューsnapshot

### 9.1 Diff種別

次の3種類を提供する。

1. **Commit Diff** — 指定commitの変更
2. **Base Diff** — base branchとの差分
3. **Branch Diff** — 指定した任意branchとの差分

#### 9.1.1 base branchの決定

Base Diffのbase branchは次の順で決める — 確定(2026-11-11、Issue #829。それまでの「upstream→`origin/HEAD`」を置き換え)。
決めた結果はセッションごとに記憶し、次にDiffを開いたときは再判定しない。

1. ユーザーが選び直した値。ユーザーはいつでも明示的にbase branchを選び直せる
2. 分岐元: そのworktreeのbranchのreflogの最古の項目`branch: Created from <ref>`の`<ref>`。作成後に起点を付け替えた記録`branch: Reset to <ref>`があれば、そちらを優先する(下記)
3. `origin/HEAD`が指す既定branch
4. どれも解決できなければユーザーが選ぶ。判定不能をmainへ丸めない

`@{upstream}`は候補にしない。push済みの作業branchではupstreamが自分と同名の`origin/<branch>`になり、
比較元が分岐元にならないためである。

分岐元は、`<ref>`を今のrepositoryで解決した完全名が`<ref>`・`refs/heads/<ref>`・`refs/remotes/<ref>`の
どれかと一致し、それがlocalかremoteのbranchで、そのworktreeのbranch自身ではない場合だけ使う。それ以外は
分岐元が無いものとして次へ進む。gitは`<ref>`を入力どおりに記録し(`HEAD`・`@`・`@{-1}`・`main~0`・commit ID
もそのまま残る)、解決は記録時ではなく今の文脈で行われる。例えば`HEAD`は今のbranch自身に、`@{-1}`は今の直前の
branchに解決されるので、一致を確かめずに使うと別のbranchを比較元にしてしまう(git 2.54.0で計測)。
最古の項目が作成の項目でない場合(reflogの一部が失効した場合)、reflogが無い場合、今は解決できない場合、
detached HEADの場合も分岐元は無いものとする。ただし最古の項目が作成の項目でなくても、下記の条件を満たす
`branch: Reset to <ref>`が残っていれば、それを分岐元とする。

**今のbranchと同名のremote-tracking refは分岐元にしない — 確定(2026-11-11、Issue #838)。** リモートにしか無い
branchを`git switch <name>`や`git switch -c <name> origin/<name>`で取ってくると、分岐元として自分と同名の
`origin/<name>`が記録される(git 2.54.0で計測)。これを採ると`@{upstream}`と同じく比較元が自分自身になるので、
分岐元が無いものとして`origin/HEAD`へ進む。対象は`origin`に限らず、`git remote`が返すすべてのremoteとする。
記録の書き方は`refs/remotes/origin/<name>`と`origin/<name>`の両方があるので、書き方では見分けない。解決した
完全名からremote名を除いた残りが、今のbranchの短い名前と等しいかで判定する。

**作成後の起点の付け替えを優先する — 確定(2026-11-11、Issue #841)。** `git checkout -B <branch> <ref>`と
`git branch -f <branch> <ref>`は、reflogに`branch: Reset to <ref>`を残す。reflogを新しい順に見て、上の条件
(解決した完全名の一致、localかremoteのbranch、自分自身でも同名のremote-tracking refでもない)を満たす最初の
`Reset to`の`<ref>`を分岐元とする。満たすものが無ければ、最古の`Created from`で判定する。

**解決した完全名の一致は、refの一覧に在る綴りで確かめる — 現在の推奨(2026-11-12、実装に合わせて記述。
Issue #842・#895)。** 上の「一致」は次のように判定する。`Created from`にも`Reset to`にも同じ判定を使う。

- 記録した`<ref>`から候補`<ref>`・`refs/heads/<ref>`・`refs/remotes/<ref>`を作り、`<ref>`を
  `rev-parse --symbolic-full-name`で解決した完全名と正準等価(NFCとNFDを同じとみなす比較)で比べる。
- 一致した候補のうち、`git for-each-ref refs/heads/ refs/remotes/`の一覧にUTF-8のバイト列で在るものだけを使う。
- 分岐元として採る綴りは、`rev-parse`の結果ではなくその候補にする。一覧に無ければ、大文字小文字や正規化だけが
  違う近い綴りのrefが在ってもそちらへ寄せず、分岐元が無いものとして次へ進む。一覧を読めないときも同じとする。

大文字小文字や正規化を区別しないvolume(macOSの既定)では、`rev-parse`は一覧に無い綴り(`Main`や、
`core.precomposeunicode=false`でのNFD)でもlooseなrefのファイルを開いて解決する。その綴りは`pack-refs`や`gc`の
後には解決できなくなるので、`rev-parse`の結果を採ると分岐元がgcの前後で変わる(git 2.54.0で計測、Issue #842)。

`core.precomposeunicode=false`のrepositoryで、refがNFDで記録がNFCの場合も、分岐元が無いものとして次へ進む。
これを意図した挙動とする(Issue #895)。この組は、NFDの名前のbranchを起点に
`git -c core.precomposeunicode=true switch -c <branch> <NFDの名前>`で作ると生じる。gitは引数をNFCに直して
記録し、`rev-parse`はpackの前はNFCの完全名を返し、packの後は解決できない。どちらでも一覧のNFDとバイト列で
一致しない(git 2.54.0、APFSで計測)。この計測では、`git init`が書いた`core.precomposeunicode=true`を`false`に
変えてから作った。既定の設定のまま生じる経路があるかを含め、実運用でこの組が生じる経路は測っていない。

次の2つは限界として残す — 確定(2026-11-11)。どちらも、比較元とそれを決めた経路がDiffの上部に出ており(§9.1.4)、
ユーザーが選び直せる。

- `git rebase --onto`での載せ替えは反映しない。reflogにcommit IDしか残らず、載せ替え先のbranch名が分からないためである(Issue #841)。
- remote-tracking refと同名のlocal branch(例: `origin/main`という名前のlocal branch)があり、記録した時点の側のrefが
  消えると、もう一方の名前空間の同名のrefを分岐元に採る。reflogには短い名前しか残らず、記録した時点の名前空間を
  判別できないためである。gitが曖昧と警告する命名でだけ起きるので、塞がない(Issue #900。git 2.54.0で計測)。

#### 9.1.2 Diff rangeの定義

Base Diffのrangeは**merge-base起点**とする。`git diff $(git merge-base <base> HEAD) HEAD`に相当し、
base branchが進んでもそのworktreeの変更だけが出る。base branch自身の進行分をレビュー範囲へ混ぜない。

Branch Diffも同じ定義に従う。Commit Diffは指定commitとその親の差分で、この規則の対象外。

#### 9.1.3 未commit変更の扱い

Base DiffとBranch Diffは、commit済みの変更に加えて**working tree・staged・untrackedをすべて含む**。
Agentが作業中の差分こそレビュー対象であり、含めなければこの機能の主用途が抜けるため。

snapshot内では出所を区別して表示する。区別はcommit済み／staged／unstaged／untracked／競合(unmerged)の
5種で、untrackedは新規ファイルとして全行追加で表示する。ignoredファイルは含めない
(§7.1のFile Browserがignoredを列挙することとは別の判断で、Diffは対象外)。

**submodule内のuntrackedファイルは観測しない — 確定(2026-10-08)。** `--ignore-submodules=untracked`
を、Diffが使う`git diff`と`git status`の両方に明示して観測する。ユーザーが自分の端末で`git diff`した結果と揃えるためで、
値を明示するのはユーザーのgit設定に観測を左右させないためである。`untracked`は`git diff`の既定と同じ値だが、`git status`の既定は
submodule内のuntrackedも報告するので、status側は`git diff`に揃えるための選択である(2026-11-03、Issue #285。git 2.50.1と2.56.0で計測)。
Close時の安全確認(§3.4)とFile Browser(§7.1)はこの決定の対象外で、submodule内のuntrackedも未保存の作業として検出するため
`--ignore-submodules=none`を明示する。submodule内の追跡ファイルの変更で
現れる`-dirty`のエントリを、通常のファイルではなくsubmoduleとして識別する修正は、この決定とは別にIssue #368で扱う。

**競合(unmerged) — 確定(2026-09-08)。** マージ／rebase中の競合ファイルは一覧とDiffに表示するが、
**コメント送信の対象外**とする。解決が進むにつれて行が動くファイルにコメントanchor(§9.2)を張らない
ためである。§9.2のcomment anchorが持つ6要素の構造自体は変更しない。

**競合(unmerged)の情報源と本文 — 確定(2026-09-09)。** 競合ファイルの一覧は`git status --porcelain=v2`の`u`レコードから作る。`git diff`が出すcombined diff(`diff --cc`)と`git diff --cached`が出す`* Unmerged path`はどちらも通常のpatch形式と別物で、パーサは既知のレコードとして読み飛ばすだけにする — 「このパスは競合中」という一次情報はstatusが持っており、そちらだけを使う方が版数差に強い(git 2.50.1で実測: 競合中のパスは`git diff`／`git diff --cached`のどちらにも`diff --git`形式では現れず、unstaged側は`diff --cc`と`* Unmerged path`の両方を出す)。P2では**差分本文(combined diff)を表示せず**、一覧に競合中として出したうえで、開いたときに本文を表示しない理由を明示する。黙って空にしないことが要求であり、本文の表示方法は未確定として§25に残す。競合中でも`u`レコードのXY(例: `UU`／`AA`／`DU`)とstage 1/2/3のOIDは保持し、状態を「変更」へ丸めない(§12.3)。

#### 9.1.4 範囲の表示 — 現在の推奨

Drawer内で比較元を指定してDiffを見る(§1.2)以上、いま何と何を比べているかが画面から分からなければ
指定した意味が無い。Diff paneの上部に次の4項目を出す。値はsnapshotを開いた時点のもので、
開いた後にHEADが動いても書き換えない(動いたことは§9.3の変更通知が伝える)。

| 項目 | Base Diff | Branch Diff | Commit Diff |
| --- | --- | --- | --- |
| 対象 | セッションの表示名(現在の推奨は§5.3の見出しと同じ作業ツリーのディレクトリ名と連番。Project Rootのセッションの表示名は§25で未確定)、HEADの短いOID(commitの無いbranchなら「commit なし」) | 同左 | 同左 |
| 比較元 | base branch名と、それを決めた経路(分岐元／origin/HEAD／ユーザーの選択。§9.1.1) | 選んだbranch名 | commitの短いOIDとsubject |
| 起点 | merge-baseの短いOIDと、merge-base起点であること(§9.1.2) | 同左 | 指定commitの親。親の無いcommitは空tree |
| 範囲 | §9.1.3の5区分それぞれのファイル数(0件の区分も出す)と、ignoredを含まないこと | 同左 | そのcommitと親の差分であり、未commit変更を含まないこと |

- HEADを観測できなかった場合は空欄にせず、観測できなかったと出す(§12.3と同じく丸めない)。
- 共通祖先が無くmerge-baseを求められない場合はsnapshotを作らず、その理由を表示する。空treeやroot commitを
  起点に代えると§9.1.2と別の範囲になるため。
- 「共通祖先が無い」と表示するのは、それを裏づけられる場合に限る。`git merge-base`は、共通祖先が無い場合と、
  在っても辿れない場合とで同じ結果(出力なしの終了コード1)を返す(git 2.50.1／2.55.0で実測)。辿れない場合とは、
  shallow cloneで共通祖先がshallowの境界より古い場合と、`git replace --graft`や`info/grafts`が親を切っている
  場合である。そこで、shallowでない・`refs/replace/`と`info/grafts`が無い・stderrに何も出ていない、のすべてを
  確かめられたときだけ「共通祖先が無い」とし、それ以外は「merge-baseを求められなかった(共通祖先が無いとは
  限らない)」と理由を添えて表示する(§12.3と同じく、不明を既知の値に丸めない)。stderrを条件に含めるのは、
  同名のtagとbranchがあるとgitはtagを選び、warningを出したうえで別のrefと比べるためである。
- merge commitは比べる親が§9.1.2で定まっていないため、Commit Diffを作らない。commitの一覧ではmerge commitで
  あることを示す。

比較先(Branch Diffの比較先とBase Diffのbaseの選び直し)は、**同じProjectの他のActiveなタスクのbranch**、
local branch、remote branchの順に区画を分けて並べ、文字列で絞り込めるようにする。並行タスクの成果と
比べることが主な用途で、ref名を平たく並べるだけでは探せないため。Commit Diffのcommit一覧は一定件数ずつ
追加で読み込めるようにする。

### 9.2 コメント

- Diffの行または範囲にローカルレビューコメントを付けられる。
- コメント単体でAgentへ送信できる。
- 複数コメントをReview batchとしてまとめてAgentへ送信できる。
- GitHub PR reviewへの直接投稿は行わない。

コメントのanchorは`(snapshot ID, 出所, ファイルパス, 側 (old／new), 行範囲, 対象行のテキストハッシュ)`で表す。
**出所**は§9.1.3の区分のうちcommit済み／staged／unstaged／untrackedで、これが無いと行が一意に定まらない。
競合(unmerged)はコメント送信の対象外(§9.1.3)のため、anchorの出所には現れない。
§9.1.3が同じファイルの複数区分への同時出現を要求しており、区分ごとに内容の違う差分になるため、
`(snapshot ID, パス, 側, 行範囲)`だけではどの区分の行を指すか決まらない(隔離repoで実測)。
snapshotは§9.3のとおり不変なので出所まで含めれば行番号だけで一意に定まるが、テキストハッシュを併せ持つことで
Agentへ送る文面へ元コードを添える際にsnapshot本体を引かずに済み、記録が後から壊れていないことも検証できる。
ハッシュは新しいsnapshotへコメントを推測追従させるためのものではない (§9.3の禁止は維持する)。

コメントの送信先は、そのworktreeの**実装Agent pane**とする。Consultation paneへは送らず、相談機能とレビュー修正依頼の役割を分離する。
実装Agent paneは§12.7の**メインpane**と同一の登録先を指し、特定方法も§12.7に従う。未登録のworktreeでは送信操作を無効にし、
どのpaneへ送るかをTerminalが推測しない。

#### 9.2.1 テキスト注入の制約

送信は§4.1の`load-buffer` + `paste-buffer -p`で行う。tmux 3.4での実測にもとづき、次の3点を設計上の性質として扱う。§10の`Ask Agent`も同じ経路を使う。

1. **bracketed pasteが効くかは、受け側paneのその瞬間の状態で決まる。** tmuxが`ESC[200~`／`ESC[201~`で括るのはpane上のアプリがDECSET 2004を立てているときだけで、括らないときも本文のLFはCR(= Enter)へ変換して届く。つまり**送ったコメントが受け側次第で実行され得る**。同じアプリでも状態次第で変わり(bracketed paste対応のvim 9.1でも、normal modeでは注入したコマンドが実行された)、「このAgentなら安全」というアプリ単位の判断は成り立たない。DECSET 2004の状態はtmux 3.4のformatに無く、**注入側から観測できない**ため、これは残存リスクとして受け入れる。Terminalが塞げるのは`pane_in_mode`(copy-mode等)と`pane_input_off`だけである。
2. **bracketed pasteにescapeが無い。** 本文中の`ESC[201~`が受け側でpasteを打ち切り、残りが打鍵として届いて実行される。本文を黙って書き換えるとレビューコメントが壊れるため、tab／LF／CR以外のC0・DEL・C1を含むテキストは**加工せず拒否**して呼び出し側へ返す。
3. **注入テキストは一時的にディスクへ載る。** 外部プロセス実行層が子プロセスへstdinを渡さない方針のため`load-buffer -`が使えず、所有者だけが読める一時ファイルを経由する。

#### 9.2.2 送信可否の判定 — 確定(2026-09-08)

Diffレビューコメントの送信可否は、送信先paneの正規化状態で決まる。**送信を許可するのは
`Idle`と`Completed`(Ready for Review)の2状態だけ**とし、`Working`／`Question`／`Permission`／
`Error`／`Unknown`、および**そのpaneの状態エントリが存在しない場合**は送信操作を無効化して、
「先にpane側の処理を進めてから送信する」旨をUIに表示する。コメントは破棄せずUI側に保持し、
送信可能な状態になったら送れる。

理由:

- `Completed`のpaneは空の入力欄で次のプロンプトを待っており、`Idle`と同じ安全性を持つ。
  §9.2の主フロー(Agentが実装を終える → 人がDiffを見る → コメントを送る)はこの状態で起きるため、
  ここを不可にすると機能そのものが成立しない。**実測上、Agentが作業を終えたpaneは`Idle`ではなく
  `Completed`になる** — `Idle`は起動直後の限られた区間でしか観測されない(Gate 3、Issue #240)。
- `Question`はAgentの質問への回答欄、`Permission`は許可応答であり、コメント本文がそれらへの回答として
  解釈される。
- `Working`ではpaneのプロセス終了後にコメント本文がシェルのコマンドとして実行される(実測、Issue #240)。
- `Error`はAgentが落ちてpaneが素のシェルへ戻っている場合を含み、そのとき`Working`と同じ経路で
  コメント本文が実行される。
- `Unknown`は丸めない(§12.3で確定)ので送信不可側に置く。状態エントリが存在しない場合(ユーザーが
  素のシェルpaneをメインpaneに選んだ場合や、process fallbackがpaneを一覧に出さない場合)も同じ理由で
  送信不可とする。

許可集合は実装上も1箇所で定義し、UIの有効・無効と実際の送信経路が別々に判定しないこと。
二重判定は片方だけが直る抜け道になる。

送信を`Idle`と`Completed`に限定したことで、制約1(受け側次第で本文が実行され得ること)が及ぶ範囲は、
どちらも空の入力欄が次のプロンプトを待っている状態であり、人がAgentへプロンプトを送る通常の送信操作と
地続きになる。送信前に制約1を個別に警告するUIは不要と判断し、確定した
(§25に残っていた当該項目は解消)。

### 9.3 snapshot

Diffは開いた時点でsnapshotとして固定する。Agentが裏で変更を続けても、レビュー中の表示とコメント位置を自動で動かさない。

**Diffを開いたら、ボタン操作を待たずにsnapshotを作って表示する。種類(Commit／Base／Branch)や比較先を選び直したときも、新しいsnapshotを作って表示する — 確定(2026-11-11、ユーザーの要望、Issue #830)。** 既にsnapshotがあれば、開き直しても作り直さない。

細部は現在の推奨とする(Issue #830)。比較元を判定できない場合やCommit Diffでcommitを選んでいない場合は、作らずに選ばせる。選び直した先で作れない場合は、直前のsnapshotを表示したままにし、gitの失敗はその理由をバナーに出す(作れない理由が比較元や比較先の未選択なら、それは選択欄の表示で示す)。Gitの情報の読み込みやsnapshotの作成が失敗・中断した場合は、次に開いたときにもう一度試す。

```text
Diff snapshot opened
        ↓
Agent changes files
        ↓
Viewer shows "files changed since this diff was opened"
        ↓
User selects Refresh
        ↓
New snapshot is created
        ↓
Old snapshot and its comments are kept
```

Base／BranchのDiffに添えるHEADは最後の`git status`から読むので、merge-baseを計算している間にHEADが動くと、計算に使ったcommitと表示のHEADが一致しないことがある。次の観測で「変更あり」のバナーが出て解消するので、残存挙動として直さない(2026-11-09、Issue #634)。

Refreshは既存snapshotの上書きではなく、新しいsnapshotの作成である。古いコメントを新Diffへ推測追従させない。

コメントは移さない代わりに、表示中以外のsnapshotに未送信のコメントがあれば、その件数をバナーに出し、
そのsnapshotを開けるようにする。複数のsnapshotにあるときは、snapshotの数と合計件数を出す。どのsnapshotを開くかは下の箇条書きで定める。
送信済みのコメントは数えない(Issue #245)。

過去のsnapshotを一覧から選ぶ履歴メニューは置かない — 確定(2026-11-11、Issue #830)。代わりに次のようにする(現在の推奨、Issue #830)。

- 過去のsnapshotを表示している間は、最新のsnapshotへ戻る操作を出す。
- 上のバナーから開くsnapshotは、表示中より古いもののうち最新のものとし、無ければ最新のものとする。表示中が最新の場合(通常)は、未送信のコメントがあるsnapshotのうち最新のものになる(Issue #245で決めた動きと同じ)。繰り返し開くと、未送信のコメントがあるsnapshotを新しい順に巡り、最も古いものの次は最新のものへ戻る。履歴メニューが無いので、3つ以上に未送信のコメントがあるときも、すべてへ辿れるようにするためである。

Diff snapshotにレビューの状態(`Reviewing`／`Reviewed`)は持たせない — 確定(2026-11-11、Issue #830で廃止)。
Agentの実装サイクル、修正回、レビュー回の対応関係もTerminal側で管理しない。

## 10. Ask AgentとConsultation Log

> 注: UI名称はAgent非依存の`Ask Agent`とすることで確定した(旧称: `Ask Claude`)。実行時に使うAgent CLIは、**起動のたびにユーザーが選ぶ — 確定(2026-10-08)**。Projectごとの既定は持たない。

### 10.1 質問の起点

次の対象から質問を開始できる。

- Code Viewerの選択行／行範囲
- Diffの選択範囲
- Evidence画像または注釈
- 過去のCode／Diff履歴

2026-11-12に「複数の検索結果」を起点から外した(§8.1)。

### 10.2 Consultation pane

- 各worktreeに相談用paneを1つ持つ。
- pane自体は再利用する。
- `Ask Agent`ごとのAgent sessionは原則fresh contextにする。
- 必要なら現在のconsultationを継続できる。
- 新規質問のデフォルトは`New conversation`とする。
- Agentはそのworktreeをcwdとして起動し、必要に応じて自由に他ファイル、Git履歴、テスト等を調査できる。
- Terminalは巨大なcontext builderを持たず、「何について質問したか」を起点情報として渡す。

macOSのアプリでは回答を右サイドパネルに表示し、コード等を見ながら相談できる。スマートフォンではsheet／overlay表示とする(Clientでの提供は未確定、§20.4)。これは独自Chat backendではなく、背後の通常Agent paneを別表現で見せる位置付けである。

### 10.3 Consultation Log

Agent sessionのresume履歴とは別に、TerminalがProject単位で永続保存する。

保存対象:

- 質問
- 最終回答
- 質問の起点Context
- 選択したコード／Diffのsnapshot
- Evidenceと注釈の参照
- commit hash、file path、line range等のGit参照情報
- 作成日時
- 元worktreeとそのActive／Closed状態

保存しないもの:

- Agent内部の全tool call
- 読み取った全ファイル一覧
- Agent sessionの完全ログ
- Gitにcommitする相談履歴ファイル

worktree削除後もsnapshotで当時の質問対象を確認できる。Git参照が有効なら、そのcommit時点のrepositoryへも辿れる。

過去ログから`Ask new question`を実行する場合は、過去sessionをresumeせず、fresh sessionを開始する。過去ログを新しい質問へ渡す場合は明示的に選択する。

## 11. 質問UIと通知

### 11.1 質問UIの優先順位

1. Agentネイティブの質問UIを最優先する。
2. AgentネイティブUIが使えない場合だけ、Terminal共通Questions UIをfallbackとして利用する。
3. TerminalはAgentの質問システムを置き換えない。

**fallbackの受け取り方 — 確定(2026-10-08)。** Terminal共通Questions UIは、Agent側が自分のpaneの
ユーザー変数(§12.7と同じ経路)へ書いた質問を読んで表示し、人が書いた回答をテキスト注入(§9.2.1)で
そのpaneへ送る。worktree内のファイルは読まない。値の表現は§12.7で決めた連携変数の表現に従う。
Agent側がどの場合にネイティブUIではなくfallbackを使うか(§31)は、Terminalの仕様では扱わない。

全worktree横断のQuestions Inboxは作らない。質問待ちはセッションの状態で把握し、対象worktreeを開いて対応する。

質問待ちセッションを開くと、Terminal表示を維持したまま質問カードをoverlayする。閉じれば通常Terminal操作へ戻れる。

### 11.2 通知

通知はモバイル固有ではなく、Mac/PCとモバイルの共通機能とする。

対象は原則として、人間の対応が必要なイベントである。

- Question
- Permission
- Agent Error
- ハーネスが明示したタスク完了(§12.7)。paneの応答終了だけでは完了通知しない
- 長時間継続する`Unknown`(既定OFF。下記)

通知種別は個別にON/OFFできるようにする。

通知を開いた場合、対象worktreeだけでなく対応箇所までdeep linkする。

| 通知 | 遷移先 |
|---|---|
| Question | worktree → 該当pane → 質問overlay |
| Permission | worktree → 該当pane |
| Error | worktree → 該当pane／詳細 |
| タスク完了 | 対象worktree。明示的なレビュー対象がある場合はその対象 |

通知上でAllow／Denyなどを直接実行する機能は対象外とする。

モバイルへのPush通知は、軽量な通知中継をopt-inで利用する方式とする(確定)。中継へ送るpayloadはworktree ID・通知種別などの最小限に留め、コードやTerminal出力を含めない。中継を有効にしない場合は、hostへ接続中のローカル通知のみとなる。

**通知中継の経路 — 未確定(2026-11-08に見直し)。** 2026-10-08に「通知中継はApple CloudKitに担わせ、
自前の中継サーバは置かない」と確定したが、CloudKitには、アプリが動いていない間のAndroidの機器へ
通知を届ける経路(FCM等)が無く、Androidを含む利用形態(§20.1)を満たさないため、この確定を取り消す。CloudKitを前提にしていた「同じApple IDでの
サインインをpairingの代わりにする」も取り消す。次の要求は引き継ぐ。

- opt-inであること。payloadを最小限にすること(worktree ID・通知種別・Mac名だけ。コードやTerminal出力を
  載せない)。
- 利用者が増えてもPush配信の費用が増えないこと(2026-10-08にCloudKitを選んだ理由)。

モバイルOSがアプリを止めている間にも届けるには、通常は各OSのPush基盤(AppleはAPNs、AndroidはFCM)を通す
必要がある。候補は、iOSはCloudKit・Androidは別の経路と分ける案や、両OSへ届く1つの中継を使う案であり、選定は
未確定とする(§25)。導入はClientからの遠隔操作の後とする(§20.8)。

**モバイル初版の利用条件 — 撤回(2026-11-08)。** 2026-09-07に確定した「Mac側アプリを起動したまま、外出先で
iPhoneをロックし、モバイルアプリを開いていない間にも判断待ちとタスク完了の通知が届くこと」をモバイル初版の
利用条件とする決定は撤回し、導入順序を§20.8に置き換える。

**通知の重複・再接続・消失した対象 — 確定(2026-10-08)。**

- 判断待ち(Question／Permission／Error)の通知は、その状態へ入った遷移1回につき1回とする。状態に
  留まっている間は再通知せず、一度抜けて再び入ったときに新しく通知する。
- モバイルの再接続時や通知中継の復旧時は、切断中に起きて未配達かつ未対応の判断待ちを「判断待ちがN件
  あります」の1件にまとめて通知し、開くとOverview(§13)へ移る。配達済みの通知は数えない。
- 通知を開いたとき対象paneが既に無ければ対象worktreeのセッションを、worktreeも無ければOverviewを開き、
  通知元が既に終了していることを表示する。
- 長時間継続する`Unknown`の通知は既定でOFFとする。`Unknown`は判定できないことを表すだけで、人間の
  対応が必要とは限らないためである。ONにした場合の既定の継続時間は10分とする。

**Macのローカル通知の起動直後・前面時・bundle外 — 現在の推奨(2026-10-09、Issue #190)。**

- 起動直後と、Projectの追加・worktreeのActive化・セッションの追加で観測が始まった直後は、セッション(tmux session)
  ごとの最初の観測を基準とし、遷移とみなさない(観測はセッション単位、§12.2)。基準は「そのsessionの全paneに
  ついてAdapterの最初の結果が揃った観測」とする。観測の最初の配信はAdapterの結果がまだ無く空になるので、それを基準にすると次の観測で
  判断待ちのpaneが全部個別に鳴る(Issue #387)。
- 基準の時点で判断待ちのpaneがあれば、個別には通知せず、上の再接続時と同じ「判断待ちがN件あります」の
  1件にまとめ、開くとOverviewへ移る。起動直後はProjectとセッションごとに基準を取る時刻がずれるので、
  まとめ通知はProjectの一覧と各Projectの初回のworktree検出が終わり、観測を始めた全sessionが基準を
  取り終えた時点で出す。基準を取れないsessionが残っても、最初の候補から30秒で出す。それまでに
  判断待ちを抜けたpaneは数えない。
- 別のセッションへ移ったpaneは、移る前の状態を引き継ぐ。元のsessionの観測から消えたpaneは10秒の猶予の
  間だけ前の状態を保ち、その間に別のsessionの観測に現れれば同じpaneとして扱う(Issue #494)。猶予から戻った
  paneは、移った先の基準の時点でも上のまとめに含めず、遷移として個別に通知する(Issue #508)。移動を
  観測できた以上、それは再起動前から続いていた判断待ちではないためである。起動直後でも、この個別の通知は
  まとめ通知の時刻を待たずに出る。
- plainな`Unknown`のpaneが別のsessionへ移り、移った先の基準の観測が計時を止めず、その後その先のsessionの状態が配信されないと、`Unknown`の経過時間が残り、Agentの終了後に長時間`Unknown`の通知が出ることがある。既定はOFFで発生条件も狭いので、残存挙動として直さない(2026-11-09、Issue #715)。
- タスク完了は、そのセッションで最初に読んだ完了表示を基準とし、その時点で既に有効なtokenは通知しない。
  再起動のたびに古い完了が鳴るのを防ぐためである。Agentプロセスを特定できなかった読み取り(`ps`を
  読めない・候補が複数)は完了表示の中身が分からないので基準にせず、その時点に在ったpaneは最初に
  判定できた読み取りを基準にする。基準の後に現れたpaneにはこの扱いを広げない(現れた直後に書かれた
  完了を飲み込むため)。**残存挙動**として、アプリの停止中に書かれた完了は
  再起動後に通知されない(Overviewとセッションの完了表示には出る)。
- アプリが前面で、対象paneのセッションがメインwindowで選択されている間は、判断待ちの通知を出さない。
  ユーザーがその画面を見ているためである。ウィンドウが複数あるときは、最後に使ったウィンドウで表示中のセッションだけを
  抑止し、並べて見えている別のウィンドウの分は通知する(2026-12-08、§5.5)。同じworktreeの別のセッションを見ているときは抑止しない — 見えて
  いないセッションの判断待ちに気づけなくなるため(2026-11-02、Issue #488)。抑止した遷移は後から出し直さない。タスク完了は前面でも出す。
- 要対応(種別不明)(§12.4.3)は判断待ちとして通知する(実測: Codex 0.159.2 の `request_user_input` の
  質問画面はこの状態として観測された)。種類の分かる判断待ちとの行き来は同じ判断待ちの続きとして
  再通知しない。ただし続きとみなすのは、その判断待ちを既に知らせた(通知した、前面時の抑止で消費した、
  または起動直後のまとめ通知に数えた)場合だけで、OFFの種類で始まった判断待ちがONの種類へ移ったら
  新しい遷移として通知する。知らせたかどうかはその時点の設定で決まり、後から設定を変えても遡らない。
  ON/OFFは他の判断待ちと別に持ち、既定はONとする。
- bundle identifierの無いプロセス(`swift run`など)では、`UNUserNotificationCenter`が例外で落ちる
  (実測)。この場合は通知を無効にして起動する。
- 通知に載せるのはProject名・タスク名・paneの短い識別(§13と同じ。メインpaneなら「メイン」)・種類だけで、
  タスク完了にはハーネスが書いた現在地(§12.7)を1行添える。コードやTerminal出力は載せない(上の最小
  payloadの原則をローカル通知にも適用する)。Questionの質問overlay(§11.1)は未実装なので、Questionの
  通知も該当paneまで移る。

**通知の取りこぼし・重複の扱い — 確定(2026-11-08、Issue #395)。**

- 判断待ちのままAgentが終了し、同じpaneで新しいAgentが同じ種類の判断待ちで始まったら、新しい遷移として
  通知する。Agentの終了とpaneの消失を区別し、Agentの終了を挟んだ判断待ちを前の判断待ちの続きとみなさない。
- 応答終了の間にAgentプロセスを特定できない読み取りが挟まっても、その後に初めて読めた完了tokenの表示と
  通知を失わない。
- 同じ(Agentプロセス, ターンの開始時刻, token)のタスク完了は、paneが別のセッションへ移っても、上の10秒の
  猶予の長さによらず1回だけ通知する。
- 完了の変数を読めなかった読み取り(tmuxの出力を解析できなかった回、値が長すぎる・改行を含むなど)も、Agentプロセスを特定できなかった
  読み取りと同じく、完了の基準にしない。
- 通知の許可がOSで拒否されているときは、設定画面に許可の状態を表示する。拒否されている間、通知は出ない。
- **残存挙動**: 基準の時点でAgentプロセスを特定できなかったか完了の変数を読めなかったpaneは、最初に判定できた読み取りを基準として
  黙って取り込むので、判定できない読み取りが続いている間に書かれた完了は通知されない。アプリの起動前に
  書かれたtokenか起動後に書かれたtokenかを、どの層も区別できないためである(古い完了が鳴る誤りと
  引き換えの取りこぼし)。
- Permissionの通知をOFFにし、要対応(種別不明)の通知をONにしていると、CodexのPermission画面が要対応
  (種別不明)として観測された回に1回通知される。これは上の「OFFの種類で始まった判断待ちがONの種類へ
  移ったら新しい遷移として通知する」の規定どおりの挙動である。

**同じpaneが2つのsessionの一覧に見える間は、遅れて届いたAgent不在が通知の記憶を消す — 残存挙動(2026-11-09、Issue #689)。** `link-window`の間と、移動の直後の1回の観測(約2秒)と、移った先の基準が揃うまでの未完の観測の間(Issue #715)に起きる。プランナーは観測の新しさを持たないので区別できず、同じ判断待ちが二度鳴ることと、Agentの不在がまとめ通知の件数を減らすことがある。pane の移動や再開で届くAgent不在を捨てない(一度終わったAgentの次の判断待ちを通知する)ほうを優先して受け入れる。

## 12. Agent Adapterと状態モデル

### 12.1 Adapter境界

TerminalにAgent Adapter層を持たせる。

```text
AgentAdapter
├─ ClaudeCodeAdapter
├─ CodexAdapter
└─ UnsupportedAgentFallback
        └─ process detection
```

各AdapterはAgent固有のhook、API、process、状態情報を利用し、Terminal共通状態へ正規化する。未対応Agentはprocess検出へfallbackする。

Agent Skill側からTerminal APIへの状態pushを必須にはしない。これによりTerminalとSkillsの密結合を避ける。

### 12.2 pane状態とworktree代表状態

pane単位ではAgent固有の詳細状態を保持できる。代表状態は以下の規則で集約する。Overviewの見出しに代表状態を出すことは要求しない(§13)。

大分類の優先順位:

```text
Needs Attention
    > Ready for Review
    > Working
    > Idle
```

`Question`、`Permission`、`Error`は`Needs Attention`として同列に扱う。種類はアイコン等で区別し、Overviewの並びは状態で変えない(§13、2026-11-08)。

Agent完了は`Needs Attention`ではなく`Ready for Review`に分類する。

**1つのworktreeに複数のセッションがあるときは、各セッションの代表状態をそのセッションのpaneだけから求める
— 確定(2026-11-01)。** どのセッションでAgentが判断を待っているかを分けて示すためである。Overview(§13)も
セッションごとに分けて並べる。

複数Agent paneがある場合でも、代表状態はセッション単位で求める。paneごとの概要と状態は
worktreeを開かずにOverviewでも確認できる(§13)。この代表状態はpane観測の集約であり、
タスク全体の完了判定ではない。応答終了とタスク完了を混同しない表示へ後続で拡張する(§12.7)。

**代表状態の表示は安定化する。** Adapterの観測をそのままセッションへ出すと、通常の作業中とアイドル中に表示が入れ替わり続ける(Gate 3記録のreplay実測: idle区間で11〜13回/分の`Idle`↔`Working`、working区間で19〜33回/分の`Working`↔`Unknown`)。この振動は**許容しない**。

- `Needs Attention`(`Question`／`Permission`／`Error`)および`Ready for Review`への遷移は**即時反映する**。人の対応が要る通知を遅らせない。
- `Idle`／`Unknown`へ**分類が変わって**入る遷移は、遷移元を問わず**9秒**保持してから反映する。保持中に、保持の対象でない分類(`Idle`／`Unknown`以外)または表示中の分類が観測されたら、保持を破棄してその観測を即時反映する。
- 保持の起点は、表示中の分類から離れた最初の観測時刻とする。保持中に`Idle`↔`Unknown`のように下位分類の間で値が変わっても**起点はリセットしない**(最後に観測した値を、最初の起点からの経過で反映する)。分類が変わらない変化(`Question`→`Permission`など)と`paneID`だけの変化は即時反映する。
- pane が1つも無い状態は、§5.2により表示上は`Idle`である。安定化でも`Idle`と同じ分類として扱う。別扱いにすると両者の往復がこの振動として表示に出る。
- 安定化は**UIへ出す代表状態にのみ適用**し、Adapterのevent stream(§12.4.1)が配信する観測そのものは加工しない。

9秒の根拠は、Gate 3の**生記録**57.4分(24 run)を実装済みAdapterへreplayした実測(2026-09-06、`Spikes/gate3/replay-swift/`)。生記録は容量のため追跡していないため、追跡している遷移列から再現すると時刻の量子化で一部の件数が1件ずれる(同ディレクトリのREADME)。分類器を書き直すと本物のAdapterと乖離するため、`ClaudeCodeAdapter`／`CodexAdapter`／`ProcessDetectionFallbackAdapter`をそのまま記録へ当てている。

- ちらつきの実体である`Working`の中断は、長さが0.25〜7.90秒に集中する(70件中64件)。次に長い中断は9.89秒で、**7.90〜9.89秒は空白帯**である。9.89秒以上の6件はcodexのターン間の実在のidle(約25秒)や画面が読めない区間(61.9秒)であり、潰してはならない。9秒は空白帯の内側に置いた値で、上下の余裕がほぼ均等(+1.10／-0.89秒)になる。
- 保持8.0／8.5／9.0／9.5秒は**いずれも表示遷移1.83回/分・実在の中断6件をすべて保持**で成績が変わらない。10秒にすると1.79回/分へわずかに下がる代わりに9.89秒のidleを潰すため、空白帯の外へ出す理由が無い。
- 9秒保持で表示遷移は4.43→1.83回/分になる。
- 保持時間を0〜30秒のどの値にしても、`Needs Attention`／`Ready for Review`の遷移時刻は保持なしの場合と一致する。保持時間を延ばしても人の対応が要る通知は遅れない。
- 数字は記録の250msサンプリング上のもので、**表示遷移の頻度は製品の予測値ではない**。Gate 3 §7.5は250msのpollingが成立しないと結論しており、`AgentObservationIntervals.signals`はこれより粗くなる。中断70件のうち55件が0.77秒以下なので、この粗さはベースライン側を大きく動かす。一方、閾値の根拠であるテール(7.90秒と9.89秒)はサンプリング間隔に対して頑健である。
- 保持を`Working`からの降格だけに限ると、`Idle`表示中に`Unknown`が一瞬入る往復が残る(5秒未満で入れ替わる`Idle`／`Unknown`表示が9秒保持で28回)。遷移元を問わない形にすると14回へ減る。これが遷移元を限定しない理由である。残る14回の大半は各runの先頭フレームで、画面の変化量を測る比較対象がまだ無く`Unknown`から始まることによる。
- ターン開始直後に`Working`を出せるかどうかは、画面テキストではなくpane単位の画面鮮度(Gate 3 §3.4、`Spikes/gate3/README.md`)で決まる。前ターンの完了マーカーは画面に残るため、画面テキストだけでは新しいターンの開始を`Ready for Review`と読んでしまう。実装済み`ClaudeCodeAdapter`を`claude-composite-r1`〜`r5`の生記録へ当てて真値区間と突き合わせると(`replay-swift --score`、真値区間と1.0秒のGUARDは`scripts/analyze.py`と同じ)、製品の`AgentObservationIntervals.signals`が使う2.0秒pollingで**working区間のrecallは0.953**、残る誤判定は**`Ready for Review`を先に出す21フレーム(443中4.7%)**だけである。9秒保持を当てた表示では、working真値区間1084.0秒のうち表示が`Working`でない時間は60.0秒(5.5%)、最長の連続は4.0秒(2 poll分)である。250ms pollingではrecall 0.738で、取りこぼしは`Unknown`65・`Ready for Review`44・`Idle`7フレームになる。`Permission`区間の危険な誤判定はどちらの間隔でも0.000。**ターン開始直後の検出については、この4.7%を許容する — 確定(2026-11-02、Issue #562)**(判断待ちの検出の偏りは§12.6で確定)。数字は下の最小変化行数(claudeは2)を入れた製品の設定での値で、1行の変化も出力とみなしていた時点の値(recall 0.995、先出し443中0.45%、250msでrecall 0.867)から下の再採点のとおり変わった。待機中の書き換えを`Working`と読む誤り(idle真値区間の78%)を1.2%へ減らす代償として受け入れる。その後、ツールの実行待ちでspinnerの行だけが変わる間に前ターンの完了マーカーで`Ready for Review`を出していた誤判定を、spinnerの行と完了マーカーの位置(最後の送信済みプロンプトより下か)で除いた(Issue #627、`Spikes/gate3/README.md` §6.5)。同じ記録で2.0秒pollingのworking recallは1.000、`Ready for Review`の先出しは0フレームになり、250msではrecall 0.867(取りこぼしは`Unknown`59フレーム)になった。9秒保持を当てた表示でも、working真値区間1084.0秒のうち表示が`Working`でない時間は0.0秒になった。他の状態の判定は1フレームも変わっていない。
- 同じpollingの粗さは、`Working`の検出率を上げる代わりに`Idle`の検出率を下げる。同じ`--score`出力で`Idle`区間のrecallは250msの0.892から2.0秒では0.763へ落ち、455フレーム中98が`Working`になる。さらに製品の`WorktreeRepresentativeStateStabilizer`(保持9秒)を同じidle真値区間へ当てると、GUARDを除いた23.0秒のうち表示が`Working`のままの時間が12.8〜22.5秒を占める(5 run×8位相、2.0秒polling)。
- 原因は、画面が変化した=出力があった、という仮定が成り立たないことである。250ms分解能で数え直すと、idle真値区間の独立した画面変化は**5 run合計10件で全件が1行**(GUARD 1.0秒。GUARDを外すと14件)であり、周期的な入れ替えではなく**起動直後に一回限りで起きるステータス行の遷移**がrunあたり2件あるだけである。**`completed-left`(ターン後の放置、55秒×5 run)の画面変化は0件**で、放置中の`Ready for Review`は元から正しく表示できていた。
- **この記録で測れているのは起動後25秒のidle区間だけである。** claudeの`idle`真値区間は各runに1本(25.0秒)しか存在せず、日常の長い待機はGate 3の記録に含まれない。以下の数字をその範囲を超えて一般化しない。
- 対策として、出力とみなす画面変化に**最小変化行数**を設けた。直前の観測とindex単位で比較して`AgentAdapter.minimumChangedLinesForScreenActivity`行以上違うときだけ鮮度を0へ戻す。既定は1(従来の挙動)で、2を宣言するのは`ClaudeCodeAdapter`だけである。2は推測ではなく実測の分離点で、250ms分解能ではidle側の画面変化10件が全件1行、working側は180件中99件が2行以上(`Spikes/gate3/README.md` §13.1)。codexはworking 196件中95件が1行だけの変化(spinnerのコマ送り)なので、同じ値を共有せず既定の1に据え置く。
- 再採点(同じ`replay-swift --score`、2.0秒polling、5 run×8位相の合算)では`Idle`区間のrecallが0.763→0.976になり、9秒保持を当てた表示でidle真値区間990.0秒のうち`Working`のままの時間が770.0秒(78%)→12.0秒(1.2%)、最長の連続が24.0→12.0秒へ下がる。代償はworking真値区間1084.0秒のうち表示が`Working`でない時間が4.0→60.0秒(5.5%)で、行き先は`Ready for Review`側の危険側でない誤りである(recall 0.995→0.953)。`Permission`区間の危険な誤判定は0.000のまま、`Permission`のrecallも1.000で変わらない。**保持9秒と保持の対象範囲は変更していない。**

### 12.3 Unknown

Agent processの存在は確認できるが、Adapterが状態を確定できない場合は推測で`Working`や`Idle`へ丸めず、正式な`Unknown`状態とする。

- 一時的な`Unknown`では通知しない。
- 長時間継続した場合の通知は既定でOFFとし、ONのときは設定した時間を超えて継続した場合に通知する。既定の時間は10分とする(§11.2)。
- `Unknown`からAdapter名、最終成功時刻、エラー詳細を確認できる。
- Agentそのものの失敗とAdapterの状態取得失敗を混同しない。

### 12.4 Adapter API形状

**確定(2026-09-03)。** 根拠はPoC Gate 3の実測(§24、`Spikes/gate3/README.md`)。

#### 12.4.1 状態取得はevent購読を基本形とする

`AgentAdapter`の主APIは、pane単位の状態観測を流し続けるevent streamとする。pollingするかどうかはAdapter内部の実装詳細であり、API面には出さない。

根拠: 信号ごとに最適な取得頻度が違う。hookはeventとして届き、tmux formatはpollingで読み、process観測は高コストで低頻度にしたい。呼び出し側が単一の間隔を決める形にすると、この差を吸収できない。

#### 12.4.2 生存確認と状態観測を分ける

「Agent processが存在するか」の確認と、「そのAgentがどの状態か」の観測を別APIとする。

根拠は2つ。

- process table全走査の実測コストが、tmuxからの状態取得の8倍あり、観測コストを支配する。両者を1つの呼び出しに束ねると頻度を分けられない。
- Agent processを強制終了しても、paneには直前の描画が残り続ける。画面由来の判定は、生存確認を先に通していないと死んだAgentの状態を出し続ける。

**`Agent processが居ない`は`Unknown`ではない。** §12.3の`Unknown`はprocessの存在が確認できている場合に限る。

**画面の変化の履歴はAgentのプロセスごとに持つ — 確定(2026-11-02、Issue #546)。** 画面の変化量を測る比較対象(§12.2の画面鮮度)は、paneではなく、そのpaneで動いているAgentのプロセスに結び付ける。

- 同じプロセスなら、paneが別のsessionへ移っても(tmuxの`join-pane`など)履歴を引き継ぐ。移動の直後に始まった`Working`を見落とさないためである。
- プロセスが変われば履歴を引き継がない。同じpaneでAgentを起動し直した場合もこれに当たる。比較対象の無い最初の採取は`Unknown`とする(§12.3)。前のAgentが残した画面から、新しいAgentを`Working`と読まないためであり、上の「死んだAgentの状態を出し続けない」と同じ理由である。

根拠: Issue #537の計測。移動先の観測の開始で引く別のAdapterの生存確認と、移動元の観測の後始末とが、どちらも同じpaneの履歴を消していた。両方が重なると、移動の直後に始まって約2.7〜5.5秒以内に終わる`Working`を見落とした(3.9秒の`Working`で8回中5回)。履歴を消さないだけだと、同じpaneで起動し直したAgentが前のAgentの画面を引き継ぐため、鍵をプロセスにした。

#### 12.4.3 種別不明の注意状態を表現できるようにする

状態観測の結果には、`AgentState`とは別に§12.2の大分類を持たせる。種別まで確定できなくても「注意が要る」ことだけは伝えられるようにするためである。

根拠: Agentによっては「操作待ちである」ことだけを外部へ出し、それが`Permission`なのか`Question`なのかを区別できない形で提供する。この場合に`Unknown`へ丸めると、Tier上取得できている情報を捨て、`Needs Attention`として通知できなくなる。

`AgentState`の7状態の語彙自体は変更しない(§12.2、§12.3)。

#### 12.4.4 `Unknown`の理由は型で持つ

`Unknown`には理由を列挙型で持たせ、表示専用の文字列とは分ける。

根拠: 「画面を読めない」「信号が存在しない」「Adapterが判断できない」はUIでの扱いが別物である。文字列だけで持つと、UI側が理由で分岐したくなった時に文字列解析が必要になる。§12.3が要求する「Agentそのものの失敗とAdapterの状態取得失敗を混同しない」も、型で持って初めて機械的に守れる。

### 12.5 Adapterが使う信号の採用基準

Adapterが状態判定に使ってよい信号は、**PoC Gate 3の記録で採点され、`Spikes/gate3/README.md` §6の混同行列に検出率・誤判定率の数字が残っているものに限る(例外は本節の後段)。** 「スパイクの記録に写っている」ことは採用根拠にならない。

採点されていない信号を使いたい場合は、`Spikes/gate3/scripts/analyze.py`の分類器へ加えて記録をreplayで再採点し、混同行列を更新してから採用する。記録は保存されているため再採点は安価である。**コード上の根拠コメントで代替することは認めない。**

ただし「再採点は安価」が成り立つのは、**その信号が記録に写っている場合だけ**である。Gate 3の記録は`capture-pane -p`で採っており文字属性(SGR)を持たないため、**属性に依存する信号は既存記録では再採点できず、対象を絞った再記録が要る**。Issue #217のdim属性(Claude Codeの入力欄で、プレースホルダと利用者の入力を分ける唯一の手掛かり)がこれに当たり、recorderを`capture-pane -e -p`へ変えてClaude Codeのcompositeシナリオだけを現行版で採り直したうえで採用した(`Spikes/gate3/README.md` §6.4。旧版の行は版数ドリフトの記録として残してある)。

この基準は、採点していないルールを足したことで`working`の検出率が下がり`idle`が上がるトレードオフが、commitにも仕様にも根拠を残さないまま入っていた実例を受けたものである。今後のAdapter実装の完了条件はこの節を参照する。

**Gate 3の記録に写っていない画面の信号は、混同行列の数字が無くても採用してよい — 確定(2026-11-09)。** 対象は、中断と履歴へ書くコマンドの後、引用された確認画面、Codexの更新の確認、`⎿`だけのAPIの失敗などである。条件は、実機の画面をfixtureにして固定すること、既存の記録に後退が無いことを`Spikes/gate3/replay-swift`の`--score`で確かめることの2つとする(Issue #631、#639、#645、#725、`Spikes/gate3/README.md` §6.10〜§6.12)。記録に写っている画面の信号は、この例外の対象にならない。

製品のAdapterの再採点は`replay-swift`の`--score`で行う。`analyze.py`はGate 3当時の分類器で、製品のAdapterとは判定が一致しない。

信号の**組み合わせ方**(どの信号をどう合成して7状態へ落とすか)は各Adapterの実装判断であり、この基準は個々の信号の採用可否だけを縛る。

### 12.6 状態遷移の未確定事項

- `Permission`、`Question`、`Completed`、`Error`の厳密な検出条件(Gate 3で取得可否は実測済み。`Question`に相当する状態を持たないAgentがあること、ターン中のAPIエラーはClaude Code 2.1.319の実測した接頭辞と完了行の組み合わせ(§12.8)で検出し、それ以外の文言と他のAgentは検出できないことを含む)
- PR Readyの検出元
- Adapter eventの永続化期間

**判断待ちの検出は取りこぼしを避ける側へ倒す — 確定(2026-10-08)。** `Question`／`Permission`／`Error`は、
判断待ちの区間を別の状態と読む取りこぼしを避け、判断待ちでない区間を判断待ちと読む誤検出は1 poll分
(製品のpolling間隔2.0秒)まで許容する。誤検出による通知の重複は§11.2の「状態へ入った遷移1回につき1回」で
抑える。取りこぼした判断待ちは、利用者がOverviewを見るまで気づかれないためである。`Completed`の先出しは
§12.2で許容した値(2.0秒pollingで443中4.7%、連続は最長2 poll分。2026-11-02、Issue #562)を基準とする。表示の振動を許容しないこと(§12.2)は変えない。

**Claude Codeの中断の後と履歴へ書くコマンドの後は、空の入力欄を確認して`Idle`とする — 確定(2026-11-09、Issue #631)。** 中断行より下に応答行も完了行も無い場合、または最後の送信済みプロンプトがスラッシュコマンドで、現ターンの最初の空でない行が`⎿`で始まり応答行が無い場合に限る。footerに`esc to interrupt`がある間(`!`のシェルコマンドの実行中や応答のストリーム中)と、`Running in the background`の行があるバックグラウンドの実行中は`Idle`としない。

**改行だけが残ったClaude Codeの入力欄は空欄とみなさない — 確定(2026-11-09、Issue #648)。** `❯`の行と入力欄の下側の区切りの間に行があれば、空白だけの行でも入力済みとして扱う(Diffコメントが改行の後ろに入るのを防ぐ)。区切りが見えない画面では`❯`の行だけで決める。

process fallbackについては、**process観測だけでは`Working`と`Idle`を区別できない**ことがGate 3で実測された。fallbackは推測せず`Unknown`を返す(§12.3)。

### 12.7 概要・pane状態・タスク完了の分離 — 確定(2026-09-07)

- paneの目的と現在地は短い概要として保持する。任意のハーネス連携から取得でき、連携なしでは
  手入力でも利用できる。自動要約は必須にしない。未取得の現在地やphaseをTerminalが推測しない。
- paneの状態観測と、ハーネスによるタスク完了は別の情報として扱う。既存AgentStateの語彙を
  そのままタスク完了判定に流用しない。メインpaneの応答終了やprocess終了だけで完了扱いにしない。
- タスク完了通知は、そのタスクに関連付けられたハーネスの明示信号を根拠とする。
  連携が無いときも通常Terminalと状態観測は利用できるが、タスク完了を推測して通知しない。
- メインpaneはタスクへの対応先として識別できるようにする。位置や最終選択paneから自動決定しない。
  別paneの判断待ちをメインpaneの状態で隠さない。
- メインpaneの登録は、**worktreeごとに1つ、ユーザーが明示的に選ぶ**。paneへの送信を伴う操作
  (§9.2のコメント送信等)が未登録のworktreeで起きたときは、その場で候補paneを提示して選ばせ、
  選ばれたpaneをそのworktreeのメインpaneとして記憶する。以後は既定の送信先として使い、
  ユーザーはいつでも選び直せる。初回に選ばれるまでは送信操作を無効にし、候補が1つでも自動では選ばない。
- **連携形式はtmuxのpaneユーザー変数とする — 確定(2026-10-08)。** ハーネスは自分のpane
  (`$TMUX_PANE`)へ`tmux set-option -p`で現在地やタスク完了を書き、Terminalは`list-panes`で読む。
  書き手は自分の環境変数だけでpaneを特定でき、Terminal専用APIもworktree内のファイルも要らない(§32)。
  変数名と値の表現は次のとおり(Issue #188で決定。計測はtmux 3.4と3.7c)。
  - `@awt_status` = `<agent-pid> <text>`(現在地)、`@awt_done` = `<agent-pid> turn=<ターンの開始時刻> <token>`(タスク
    完了。ターンの開始時刻はエポックミリ秒。後述の「完了tokenにターンを識別する情報を持たせる」)はハーネスが書く。`@awt_purpose` = `<text>`(目的)はアプリだけが
    書き、空にするときは`set-option -p -u`で消す。`<agent-pid>`はASCIIの10進数、区切りは半角空白1個。
  - `@awt_purpose`の値は、Overviewでの手入力と、引き渡しで受け取った値(§3.1)の2つである — 確定(2026-11-11、
    Issue #837)。2026-09-07の「目的はアプリだけが書く手入力」を改める。書き手がアプリだけであることは変えない。
    引き渡しの値は、`hostctl worktree open --purpose`(§21.4)で新しく作ったセッションのpaneにだけ、作った直後に書く。
    Overviewでの手入力は、引き渡しで書いた値もこれまでどおり上書き・削除できる。`pane_title`を書かない規則(後述)は変えない。
  - `@awt_status`／`@awt_done`の書き手のハーネスはこのリポジトリに無い(2026-11-09時点)。Terminalは両者の読み取りと`@awt_purpose`の書き込みだけを実装しており、`@awt_status`／`@awt_done`を書くのはPart IIのハーネスの担当である。
  - ハーネスは必ず`-p`(paneのoption)で書く。`@awt_*`をwindow・session・globalのoptionとして設定
    しても、paneのformatからは同じ値に見える(両版で実測)。現在地とタスク完了はPID照合で弾かれるが、
    目的は設定した範囲(window・session・全体)の全paneに現れ、アプリの`-p -u`では消せない。
  - 値の末尾に`;`を書かない。tmuxはargvの要素の末尾の`;`をコマンド区切りとして取り、`--`でも
    防げない(両版で実測: `foo;`は`foo`、`end;;`は`end;`として保存され、`;`単独は失敗する)。
    アプリは末尾が`;`の目的を書かずに拒否する。
  - 値は1行。空・見えない文字だけ・形式違反・制御文字(Cc)や行区切り(U+2028/U+2029)を含む値は「未設定」と
    同じに扱い、理由は診断用に残す。見えない文字は、default-ignorable(U+FEFF・U+200B・Hangul filler・
    variation selectorなど)と空白とする(2026-11-04、Issue #601)。アプリはこの値を目的として書かず
    削除と同じにし、目的欄の既定の表示にするpaneのtitleでも同じ判定で出さない。Cfでも
    default-ignorableでないもの(U+06DDなど)は字形を持つので見える文字に数え、U+2800は字形が空白でも
    対象外とする。tmuxは未設定・空文字・存在しないoption名をどれも空文字で返し
    区別できない(両版で実測)ので、空文字は「書かれていない」と同じに読む。ハーネスの値は
    `<agent-pid>`を必須にするので、空を書くことに意味を持たせる場面は無い。
  - `<agent-pid>`が、そのpaneの現在のAgentプロセス — `pane_pid`を根とするプロセス木で、Agent名
    (`claude`/`codex`。process検出fallbackと同じ集合)のプロセスのうち根に最も近いもの — のPIDと
    一致するときだけ受理する。同じ深さに複数あれば特定できないとして受理しない。目的はPID照合をしない。
  - 3つの変数はpane一覧と同じ1回の`list-panes -a`で読み、Agentプロセスは状態観測と共有の`ps`
    スナップショットから引く(外部プロセスの起動を増やさない)。1つのpaneの値が他のpaneの観測を壊さない
    よう、変数ごとにtmux側で値を検査し、先頭1文字の旗を付けて出す: 1024バイト超は`X`、LF・CR・
    0x1Fのいずれかを含めば`L`、不正なUTF-8なら`U`、それ以外は`v`+値(backslashを二重化)。
    読めなかった変数は未設定と同じに扱う。ただしタスク完了は、読めなかった回は未確定として直前の表示を保つ(§11.2)。
  - 計測で分かった版差と罠: 値のLFは両版とも生で出る(行区切りと区別できない)。0x1Fは3.4が`\037`、
    3.7cが生で出す。CRは3.4が`\r`、3.7cが生で出し、出力の最後の行の最後のフィールドがCRで終わると、
    行末が`\r\n`になって出力末尾の改行判定が外れる(3.7cで偽のparse failureが1件出た)。
    backslashの二重化(`s/\\/\\\\/`)は両版とも、不正なUTF-8を含む値では黙って効かなくなり、
    `\037`が区切りとして読める形で出る — そのためUTF-8の検査(`m/r`)を二重化より先に置く。
    `m/r`は不正なUTF-8に一致しない一方、globの`m:`は一致するので、LF・CR・0x1Fの検査はglobで
    行う。`n:`はバイト数を返す。`q:`は3.4で`$`の扱いが曖昧になり使えない。ユーザーoptionは展開時に
    backslashを二重化しない(3.7cの`pane_title`とは異なる)。`set-option -p`は`-u`や`--`で
    始まる値もそのまま保存した。
- **連携の残存挙動と未計測の前提(Issue #188)。** 次の3つは受け入れる残存挙動である。
  - 完了表示の解除はアプリの寿命だけ覚える。アプリの再起動直後は、paneの状態によらず有効な
    tokenがあれば完了として表示する。直前が応答終了だったか判定できないので、再起動の時点で
    ターンの途中だったpaneでも、次に応答終了から`Working`へ入るまで完了表示が残る。
  - 解除の契機は、直前の既知の状態が`Idle`/`Completed`で`Working`へ入った遷移である。応答終了の
    直後に状態観測が一時的に`Working`を誤検出すると、その時点の完了表示が解除される。逆に、次の
    ターンの始まりが`Working`として観測されないまま`Question`/`Permission`/`Error`に入ると解除されず、
    その次の応答終了から`Working`へ入るまで完了表示が残る。
  - ターンの終わりが応答終了として観測されず`Unknown`になると、直前の既知の状態が`Working`のまま
    残り、次のターンの`Working`でも完了表示が解除されない(次のtokenが書かれるまで残る)。Claude Code
    では、最終応答が画面の高さを超えて送信済みプロンプトの行が見えなくなるとこの経路に入っていたが、
    送信済みプロンプトが画面に無いときに見えている完了行は今のターンのものとして応答終了を判定する
    ようにした(送信済みプロンプトで始まるターンでは、前のターンの完了行はそのプロンプトより上にある
    ため。2.1.319の実画面で計測、Issue #382)。入力欄に文字がある・spinnerが見えている・完了行が
    見えないターンの終わりは、今も`Unknown`になりうる。逆に、`claude --continue`で再開した直後は前の
    プロセスの完了行が描き直されるので、最後のプロンプトが画面の外なら、何もしていないpaneが
    `Ready for Review`になる(危険側ではない)。プロンプトの無いターン(バックグラウンドのコマンドの
    完了で自動で始まる)では前のターンの完了行が見えたまま走るが、spinnerが見えている間は`Working`になる。
    Claude Codeのtranscriptをスクロールしている間(入力欄の上にスクロールの印が出ている間)は、今のターンの
    状態が見えないので`Unknown`とする(Issue #653)。ターンの後に上へ戻って読んでいる間も`Unknown`になり、
    スクロールしたままターンの終わりをまたいで次のプロンプトを送ると応答終了を観測できないので、前の
    ターンの完了表示が次のターンへ残る。スクロール中は`Unknown`なのでDiffコメントも送れず(§9.2.2)、端末を
    最下部へ戻すと送れる。タスク一覧が入力欄の上に出ているとスクロールの印が判定の範囲の外になり、
    この判定は効かない。スクロールしている場面は稀なので、これらは受け入れる(2026-11-08ユーザー判断)。
  - 現在のAgentプロセスを特定できない回が続く間は、直前の表示を上限なく保つ。
    Agentの不在を確定した観測で完了表示の記憶を消すが、`ps`を読めない回が続く間は
    Agentの終了を確定できないため表示を保ち、上限は設けない(Issue #650)。
  - PIDの再利用は検出しない。Agentの終了後に同じPIDが同じpaneの別Agentに付くと、前のAgentの値が通る。
  - Codexでは一致しない(計測 2026-11-08、Codex 0.166.0、Issue #375)。ツール実行シェルから見た親
    プロセス(`$PPID`)は、paneのプロセス木の外にある`app-server-daemon`のcodex(親は1、端末なし)で、
    上の規則で選ばれるAgentプロセスではない。このdaemonは複数のcodexで共有される。そのため、Codex側の
    ハーネスが`$PPID`で書いた値は受理されない。ツール実行のサンドボックス内では`ps`も拒否される。
- **Codexのハーネス連携はサポートしない — 確定(2026-11-08、Issue #375)。** 上の計測のとおりCodexの
  ハーネスはpaneのAgentプロセスのPIDを得られないが、PIDの取り方も受理条件も変えない。連携形式そのものは
  Agentに依存しないまま残し、Codexのpaneの`@awt_status`/`@awt_done`が受理されないことを受け入れる。
  そのためCodexのpaneでは現在地が空欄のままで、タスク完了の表示と通知も出ない。状態は画面の観測
  (§12.4)で判定する。目的(`@awt_purpose`)とpaneのtitleはPID照合をしないので、Codexのpaneでも使える。
- **完了tokenにターンを識別する情報を持たせる — 確定(2026-11-08、Issue #386)。** 完了tokenは2秒ごとの
  概要の読み取りで読み、状態の観測とは別の経路なので、状態の観測より遅れて読まれることがある。ターンNの
  中で書かれたtokenを読む前に応答終了から`Working`への遷移を観測すると、解除の対象は古い値になり、後から
  届いたターンNのtokenが次のターンの間ずっと完了として表示される。後から届いたtokenがターンNのものか、
  ターンN+1が書いたものかは値から区別できない。解除の時点でtokenを読み直す案は採らない。観測の遅れの間に
  短いターンN+1が書き終えたtokenを解除済みとし、そのターンの完了の表示と通知が永久に失われるためである
  (`Working`の誤表示は次の解除で直るが、取りこぼしは後から気づけない)。そこでハーネスが`@awt_done`の値に
  ターンを識別する情報を含め、アプリは解除より前のターンに書かれたtokenを、解除の後に読んでも完了として
  表示しない。
  - 値の形は`<agent-pid> turn=<エポックミリ秒> <token>`とする。`UserPromptSubmit`のhookでターンの開始時刻を
    取り(`prompt_id`ごとに保存する)、同期の`Stop`のhookが同じ`prompt_id`の値を書く。対応する開始時刻が無い
    ターン(`UserPromptSubmit`が発火しない自動のターンなど)は`Stop`の時点の時刻を書き、前のターンの値を流用
    しない(そのターンの完了を失う)。秒を1000倍した値は書かない(同じ秒に始まった次のターンの完了を失う)。`<agent-pid> <token>`の形は#386の誤表示を残すので形式違反として受理しない。`turn=`の値が`1000000000000`以上`10000000000000`未満(13桁のエポックミリ秒)でなければ形式違反とする(秒は桁が足りず完了が永久に出ず、マイクロ秒以上は永久に解除されないため)。形式違反で読み捨てた`@awt_status`/`@awt_done`は、アプリの統合ログ(subsystem `dev.local.agentworkflowterminal`、category `harness-signals`)にpaneと直し方を、観測中のsessionごとに、同じ違反が続く間は1回だけ出す(ハーネスの書き手が形の間違いに気づけるようにするため。値は記録しない)。
  - アプリは、`Idle`/`Completed`を最後に観測した`capture-pane`の発行直前の時刻tLを覚え、応答終了から
    `Working`へ入った遷移を観測したら、解除の閾値をtLまで進める(前進のみ)。tokenはターンの開始時刻が
    閾値(ミリ秒に切り捨て)より前なら解除済みとし、等しいか後なら完了とする。Completedの`capture`と次の
    ターンの開始の差は実測で約20〜80msしかないので、tLは受信の時刻にしない。
  - 残存挙動: ターンの途中で誤った`Idle`/`Completed`を観測するとtLがそのターンの開始より後ろへ動き、
    そのターンの完了が失われる。解除の後に初めて読まれた前のターンのtokenは通知されない。`Idle`/`Completed`を
    一度も観測しないままターンをまたぐと、前のターンの完了表示が次のターンへ残る。状態の観測を作り直すと
    それまでのtLの最新の値が届かず、完了の表示が次の解除まで残ることがある。アプリとhookは同じMacの時計で
    比べるので、時計が戻ると判定を誤りうる。
- **概要の優先順位は項目ごとに分ける — 確定(2026-10-08)。** 「目的」は手入力があれば手入力を優先する。
  引き渡しで受け取った値(§3.1)も、アプリが`@awt_purpose`に書いた値として手入力と同じに扱う(2026-11-11、Issue #837)。
  「現在地」は連携から得た値だけを使い、連携が無ければ空欄にする。手で書いた現在地が古くなって残り、
  観測できない現在地を表示することを避けるためである。
- **目的が未入力のときはpaneのtitleを既定の表示にする — 確定(2026-11-03、Issue #582)。** `@awt_purpose`が
  未設定のpaneでは、tmuxの`pane_title`(Claude Codeは会話の要約を書く。tmux既定の`pane-border-format`が
  paneのヘッダに出す値)を目的欄の既定の表示(入力欄のplaceholder)として出す。手入力があれば手入力を出す。
  `pane_title`は`@awt_purpose`へ書き込まない — 書くと「目的はアプリだけが書く(手入力か引き渡しの値)」という区別が崩れ、
  Agentがtitleを変えるたびにtmuxへの書き込みが走る。titleは1行の文字列として扱い、先頭の記号だけを
  剥がす — 確定(2026-11-04、Issue #604。2026-11-03の「`✳`などの接頭辞を剥がさない」をユーザーの指示で
  変更)。剥がすのは、先頭に並ぶ記号(最初のscalarがUnicodeの一般カテゴリSoであるCharacter)の並びと、
  その直後の空白で、1回だけ行う。直後に空白が無い記号(`★重要`)と記号だけのtitleは剥がさない。So以外の
  記号(`~`・`$`・`^`)は対象外で、fishが書く`~/w/h/…`は変わらない。Agentごとの書式を知らずに済ませる
  (Agent非依存)ための一般化した規則で、Claude Codeの`✳`(U+2733、直後はU+0020。2.1.318で実測)は
  この規則で剥がれる。Codexのbraille spinner(So)も直後に空白があれば剥がれる。**Codexのpaneでもtitleを
  今のまま出す — 確定(2026-11-04、Issue #589)。** Codexは状態に応じてtitleを書き換える(0.152.1の記録:
  実行中はbraille spinnerとディレクトリ名、操作待ちは`Action Required | <dir>`、待機はディレクトリ名だけ。
  `Spikes/gate3/README.md`)ので、目的欄の既定の表示は目的ではなく状態とディレクトリ名になり、Working中は
  観測のたびに変わりうる。titleが変わるたびに、Overviewは描き直される。これは
  受け入れ、状態表示としてのtitleをAdapterで見分けて出さない処理は設けない。今の版のCodexのtitleの形は
  未計測である。So全般が対象なので、ユーザーやshellが書いた`© 2026`・`🚀 Deploy`などの先頭の
  記号も剥がれる。これは一般化の代償として受け入れる。改行や制御文字を含むtitleは、剥がす前に拒否する
  (剥がす区間の空白として消して素通りさせないため)。titleはAgent自身が書いた観測値であり、Terminalが推測した要約では
  ない。ただし`@awt_status`と違ってPID照合をしないので、どのプロセスが書いたかは区別しない。値はpane一覧と
  同じ1回の`list-panes`で読み、外部プロセスの起動を増やさない。titleを設定しないAgentのpaneには、tmuxの
  既定のtitle(ホスト名)や、shellや前のAgentが書いたtitle(fishの短縮パスなど)がそのまま出る(tmux 3.8で
  実測、Issue #582のレビュー)。
- **連携由来の情報の寿命はAgentプロセス単位とする — 確定(2026-10-08)。** pane内のAgentプロセスが
  終了するか入れ替わったら、連携由来の現在地とタスク完了を破棄する(手入力の目的は残す)。タスク完了の
  表示は、同じpaneが再び`Working`になったら解除する。「再び`Working`になった」は、応答終了(`Idle`
  または`Completed`)から`Working`へ入った遷移を指す(Issue #188で解釈を明確化)。`Unknown`と観測なしの
  回は直前の既知の状態を保つ。Claude Codeではユーザーが次のプロンプトを打っている間が`Unknown`になり、
  通常の流れが`Completed`→`Unknown`→`Working`になるためである。`Question`/`Permission`から
  `Working`へ戻るのは同じターンの続きなので解除せず、`Error`からの遷移も直前が応答終了か判定できない
  ので解除しない。現在のAgentプロセスを特定できなかった回(psを読めない・候補が複数)と完了の変数を読めなかった回は表示を
  直前のまま保つが、状態の記憶と解除の閾値は進める(Issue #386、#395)。信号はどのAgentプロセスが書いたかを識別できる形にし、現在のプロセスと
  異なるものは古い信号として無視する。同じpaneでAgentを起動し直したときに、前のAgentの完了や
  現在地が残るのを防ぐためである。
- Terminal専用APIをハーネス実行の必須条件にしない(§32)。

### 12.8 trust promptとPermission信号 — 確定(2026-09-08)

Claude Code／Codexの初回起動時のtrust prompt(作業ディレクトリを信頼するかを尋ねる画面)は
**Permission信号に含める。** セッション優先度では他のPermissionと同様に`Needs Attention`として扱う(§12.2)。

信号としての採用は§12.5の基準に従う。§12.5は採点済みでない信号の使用を原則として認めないため、両CLIの
現行版で該当画面をfixture化し、Gate 3の検出率記録を再採点してから採用する必要がある。この作業自体は
Issue #252で行う。

Issue #252で採用した(2026-11-08、`Spikes/gate3/README.md` §6.6)。Claude Code 2.1.319は
`Enter to confirm · Esc to cancel`の行と、`Yes, I trust this folder`または
`Claude Code'll be able to read, edit, and execute files here.`の行(前後の空白を除いた行の一致)、
Codex 0.166.0は`Folder access`の行と、`› 1. Trust and continue`または`1. Trust and continue`の行
(前後の空白を除いた行の一致)を見る。Codexのtrust画面はpane titleに`Action Required`を出さないので、
titleより画面を先に見る。titleで絞れない分、文言を含むだけの判定では作業中の画面に出た文言
(このrepositoryのソースや設計書を読ませたときなど)でPermissionになり、Diffコメントも送れなくなるので、
2行の組み合わせに限る。

Claude CodeのPermission文言(`Do you want to `、`Esc to cancel · Tab to amend`、trust prompt)と
Question文言(`Enter to select ·`と`Type something.`)は、該当文言を含む最後の行より下に
NBSPの入力欄(`❯\u{00A0}`で始まる行)も完了行(`·\s*done\s+\d`)も無いときだけ判断待ちとする。
応答本文に引用された確認画面を判断待ちと取り違えないためである(Issue #645)。

Claude Code 2.1.348では文言が変わった(Issue #1042。変わった版は2.1.319より後、2.1.346以前としか分からない)。
trust promptの操作案内は`enter to confirm · esc to cancel`になり、旧版の行と同じに扱う。
AskUserQuestionの操作案内は形ごとに違い(`enter to select`・`enter to submit`・`space to toggle`・
`enter to confirm`。狭い幅では`↑/↓ to navigate`が出ず、`esc to cancel`も2行に割れる)、
`enter to confirm · esc to cancel`はtrust promptやplan承認と同じ文言なので、全形に共通する列2の見出し
(`  Ask · <header>`、複数問では`  Ask  <header>   …   Submit`)を使う。見出しより下に`esc to cancel`で
終わる操作案内(2行以上に割れたものはつないで見る)と選択肢の行(`❯ 1. `・`2. `)があり、見出しと操作案内の
間にも操作案内より下にも`─`や`▔`だけの行(許可・plan承認・ダイアログ・pickerの上辺)も入力欄も
完了行も無いときにQuestionとする。質問文が`Would you like to proceed?`や`Do you want to …`でも
Questionにするため、この判定は許可とplan承認より先に行う。上のPermission文言と旧版のQuestion文言も、
該当文言を含む最後の行より下に`─`や`▔`だけの行があれば判断待ちとしない(2.1.348のダイアログとpickerは
`▔`の上辺で始まるので、その上の文言は後から開いた画面のものではない。本文の引用のほか、2.1.319の質問は
選択肢の間に`─`の行を持つが、その場合は操作案内`Enter to select ·`が最後の一致行になるので影響しない)。

2.1.348のダイアログがpaneより高いと、上が切り詰められ、操作案内の直前に列1の` ↑ N more line(s)`の行が出る
(Issue #1045)。質問の見出しも許可の`Do you want to …`もこのとき画面外に出るので、次の条件で判定する。
画面のどこにも`─`や`▔`だけの行・入力欄・完了行が無く、最後の` ↑ N more line(s)`の行より下の空でない行が
1〜3行で、つなぐと`esc to cancel`で終わるか、1行だけで前後の空白を除くと`One-time Yes only:`で始まり、
どれも同じ字下げで始まるとき、字下げが2ならQuestion、1ならPermissionとする(質問と許可の操作案内の列の違い)。
cwdの外のReadの許可では、`One-time Yes only:`で始まる操作案内が幅に合わせて切り詰められる。
列2の操作案内を持つ`/model`や`/add-dir`はこの行を出さず、
plan承認の操作案内は列3で、trust promptは` ↑`の行を出さない。見出しが画面外ならpane全体がダイアログなので、
画面全体を見て本文の引用(列3に出て、下に入力欄がある)を除く。Questionの判定は許可より先に行う。
狭い幅(実測18〜33列)のtrust promptは`Yes, I trust this folder`や操作案内が2行に割れるので、隣り合う2行を
つないだものも照合する。16列では操作案内が3行に割れるので検出しない。

Codexは前後の空白を除いた行で比較し、`1. Trust and continue`または`› 1. Trust and continue`に
完全一致する最後の行より下に、`› `で始まり`› <数字>. `で始まらない行も、`Worked for `で始まる行も
無いことを条件にして、引用された確認画面を除外する(Issue #645)。選択肢のカーソルも`› `で始まるため、
`› 2. Back to Agent Command Center`などの選択肢は入力欄として扱わない。実測の範囲は幅23以上で、
高さの下限は設けない。幅23〜28ではfooterが折り返し、高さ5以下ではfooterが画面外に切れるため、
footerは必須にしない。幅20では選択肢の行が折り返すので判定できない(`Spikes/gate3/README.md` §6.10)。

Codex 0.166.0はgitのrepositoryでない
ディレクトリではtrust画面を出さなかった(task worktreeは常にrepositoryなので影響しない)。Gate 3の記録には
どちらの画面も含まれず、再採点の数字は変わらない(24本の遷移列が変更前後で一致)。

**Codexの起動時の更新の確認(`Update available`)もPermission信号に含める — 確定(2026-11-09、Issue #639)。** 新しい版が出るたびに全paneが人の入力を待って止まるので、`Needs Attention`として知らせる。
Codex 0.166.0では、前後の空白を除いた行で`Update available ·`で始まる行(幅が狭いと`·`の直後で折り返す)があり、
選択肢の行(`1. Update now`、`2. Skip`、`3. Skip until next`で始まる行。先頭の`› `は問わない。高さが低いとカーソルの周りしか見えない)の最後の行より下に、`› `で始まり`› <数字>. `で
始まらない行も、`Worked for `で始まる行も無いときだけPermissionとする。trustと同じ位置の条件で、
応答本文に引用された更新の確認を除外する。trustの判定の次、titleより先に見る。
Gate 3の記録にはこの画面は含まれない(`Spikes/gate3/README.md` §6.11)。

Claude Code 2.1.319のターン中のAPIエラーは、最後の送信済みプロンプトより下で、次のどちらかを満たし、
該当行より下に完了行(`·\s*done\s+\d`)があるときに`Error`とする(Issue #632、#725)。

- 最後の`⏺ `で始まる行が、`⏺ API Error:`、`⏺ Please run /login · API Error:`、
  `⏺ There's an issue with the selected model`のいずれかで始まる。
- `^  ⎿[ \x{00A0}]+(Not logged in · |Invalid API key · |Request timed out(?: \(|$)|Credit balance too low · |Prompt is too long · )`
  に一致する最後の行があり、その下に`⏺ `で始まる行が無い。列2に固定して深いインデントの引用を除く。

タイムアウトは`Request timed out (`で始まる形と、括弧が無い`Request timed out`だけの行を含む。
モデルの失敗は、括弧が折り返しで次の行へ移る形も含む。

Agentの本文が同じ文言で始まる画面は本物と区別できない。SGRが同じなのは、本物の403 / 404と
本文の403についてだけである。本文の404の`⏺`は`38;5;231`、`⎿`の本物の失敗は`38;5;211`、
ツールの出力は既定色である。テーマで色が変わるため、色では判定しない。
残存する制約として、`--verbose`のBashの結果が同じ文言の1行だけで本文が続かないと`Error`になる。
狭い幅(30桁付近)では文言が折り返されて取りこぼす。採取していない文言(`OAuth token revoked · `、
`Login expired · `、`Invalid auth token · `など、2.1.319のバイナリには在る)は検出しない。
Gate 3の記録にはIssue #725のこれらの画面は無いため、§12.5に従った再採点は後退の確認だけであり、
検出の確認は実画面のfixtureで行う(`Spikes/gate3/README.md` §6.12)。

**Codexの起動直後のtitleのspinnerは`Working`のままとする — 現在の推奨(2026-11-09、Issue #642)。** Codex 0.166.0は、起動後の入力欄の画面(`Ask Codex to do anything`)のままtitleの先頭にspinnerを出すことがある。MCPサーバの起動待ちの間で、応答しないMCPサーバでは約30秒(起動から約14秒〜44秒)、MCPなしでは約1.3秒だった(tmux 3.8、隔離したCODEX_HOME)。Codexが実際に処理している区間であり、`Working`の間はDiffコメントを送れないので安全側に倒れる。入力欄のプレースホルダはターン中にも出るため、画面だけではターン中と区別できない。起動の間だけ`Idle`にする条件は足さない。

## 13. 全Agent pane Overview

**Overviewの役割 — 確定(2026-09-07、2026-11-08、Issue #672に改定、2026-12-08に改定)。** 全Project／Task／Agent paneの概要と状態を一覧表示し、セッションの切り替えの場とする。ウィンドウを分けたときは、各ウィンドウのOverviewにそのウィンドウのProjectだけを出す(§5.5)。各ウィンドウの左サイドバーだけとし、既定で表示する。2026-10-08の独立したウィンドウ表示と、2026-11-02の形態の選択・選択した形態の保存は廃止する。操作の中心はAgent Terminalのままとし、各paneの概要はセッションを切り替えずに確認できる。

表示例(見出しの名前、開閉の印、表示中の印の形は現在の推奨。表示中の印を付ける行は下の「表示中の印の位置」で確定):

```text
⌄ Project A
  login-fix
  › ? メイン    ログイン不具合を修正する｜設計相談中
    ● 調査      認証エラーの発生条件を調べる
  search
    ● メイン    検索機能を追加する｜実装中
    ○ レビュー  検索APIの設計を確認｜応答終了
```

最後の行は目的が未入力で、paneのtitle(`✳ 検索APIの設計を確認`)の先頭の記号を剥がし、既定の表示として薄く出している例(§12.7)。

例の`›`は表示中の印の位置を示すための表記で、Macの画面では行の背景色(`unemphasizedSelectedContentBackgroundColor`)で示し、記号は出さない。既定の表示のtitleは`secondary`の色で、入力済みの目的より薄く出す — 現在の推奨(2026-11-10、Issue #794)。

**表示中の印の位置 — 確定(2026-11-16、ユーザーの決定、Issue #1025。2026-11-11のIssue #822の「見出しの下の最初の行」を置き換える)。** 表示中の印(行の背景色と、accessibility labelの「表示中」)は、表示中のセッションの中で、tmuxでフォーカスのあるpane(`#{pane_active}`かつ`#{window_active}`)の行に付け、ほかの行には付けない。`#{pane_active}`はwindowごとのactive paneなので、session内にwindowが複数あるとactiveなpaneが複数あり、`#{window_active}`と組み合わせて1つに決める。Overviewのpaneの行を押してそのpaneへ移ったときも、端末の中でpaneを移ったとき(tmuxのキー操作やマウス)も、印は観測で追従する。印はフォーカスのあるpaneの所在を表す。worktreeのセッションでもProject Rootのセッションでも同じで、セッションの見出しには付けない(見出しに付けるとProjectの見出しと見分けにくかった。Issue #822)。表示中でないセッションには印を付けない。セッションの見出しの文字は、表示中なら`primary`、それ以外は`secondary`の色で出す。

以下の細部は現在の推奨とする(2026-11-16、Issue #1025)。

- フォーカスのあるpaneに行が無いとき(Agentのいないshellのpane)と、フォーカスのあるpaneをまだ観測できていないときは、どの行にも印を付けない。推測で先頭の行に付けると、フォーカスの所在を誤って示す。表示中のセッションは見出しの文字色(`primary`)で分かる。
- セッションにAgentのpaneが1つも無いとき(「Agent pane なし」・「shell N」の行や、「観測中…」・「pane を観測できません」の行だけのとき)は、その行に印を付ける。
- Overviewの行を押してpaneを選べたときは、次の観測を待たずに印をその行へ移す。選ぶ前に読んだpane一覧の観測では、印を戻さない。

**マージ済みの印 — 現在の推奨(2026-11-11、Issue #879)。** worktreeのセッションの見出しには、そのworktreeのbranchが既定branchへマージ済みなら、タイトルの右に印を出す(形と文言は§5.3、判定とその再利用は§3.4)。どのworktreeをCloseしてよいかをOverviewで分かるようにするためである。Overviewは印のために見出しのあるworktreeのbranchを観測のたびに読むが、重い判定はアプリ全体で1件ずつ順に回し、UIを止めない。

**選択と操作 — 確定(2026-11-08、Issue #672)。** Overviewの行を選ぶとそのセッションを表示中のセッションにする。別のProjectの行ならProjectも切り替える。paneの行を選ぶと該当paneへ直接移動する。新規セッション、Closeなどの操作はOverviewの見出しの右クリックへ移し、Projectの追加もOverviewの中に置く(`+`ボタンなど)。質問への回答、Agentの停止、PR操作をOverviewから行わないことは変えない。

**Project名を伏せる — 確定(2026-11-12、Issue #1001)。** 複数のProjectを登録した画面を人に見せるときのために、Projectごとに名前を伏せて表示できるようにする。設定は設定画面(⌘,)のProjectタブのチェックだけで行い、メニューは置かず、ショートカットも割り当てない(誤って切り替わるのを避けるため)。Projectタブは登録済みのProjectを並べ、チェックしたProjectだけを伏せる(2026-11-12にメニューのチェックリストから改めた。ユーザーの決定、Issue #1016)。伏せるチェックは、下の「並び順」のProjectの一覧の各行に置く(2026-11-13)。伏せた名前は、1文字目をそのまま出し、残りを伏字にする。伏せるのはアプリのUIだけで、設定画面のProjectの一覧(伏せるProjectのチェックと、到達できないProjectを載せる。§5.4)は、どれを伏せるか選ぶために本名のまま出す。worktree名(セッションの見出し)は伏せない。tmuxのsession名(§3.5。Project Rootではrepository名を含む)は変えず、端末の中のプロンプトやパスも対象にしない。

以下の細部は現在の推奨とする(2026-11-12、Issue #1001の実装で選んだ既定)。伏字は名前の長さによらず`•`3個に固定する(`agent-workflow-terminal`は`a•••`。長さを漏らさないため)。Projectタブでは、Projectの一覧(伏せるチェックと並べ替え。下の「並び順」)を到達できないProjectの一覧より前に置く。Projectが1つも無ければその旨を出す(Issue #1016)。伏せる箇所は、OverviewのProjectの見出し、通知のタイトル(§11.2)、Agentの起動コマンドのシートの見出し、登録解除の確認と警告である。Closeのシート(§3.4)は、伏せたProjectではworktreeのフルパスではなくディレクトリ名だけを出す。チェックの状態はProjectの登録(§16.1)と同じファイルに保存し、再起動後も引き継ぐ。

**見出しの右クリックの割り当て — 現在の推奨(2026-11-08)。**

- Projectの見出し: Project Rootで新規セッション(「新規セッション (Project Root)」)、Project Rootで新規セッションを開いてAgentも起動(「新規セッションで Agent を起動 (Project Root)」)、`Inactive`のworktreeをActiveにする、Projectの登録解除(§16.1)、Agentの起動コマンドの設定(§3.1)、新規ウィンドウへの切り出しと既存のウィンドウへの結合(§5.5。この2つを見出しの右クリックに置くことは2026-12-08に確定)。`+ New Task`は通常の新規セッションに相当する。
- セッションの見出し: 同じディレクトリで新規セッション(「新規セッション」)、同じディレクトリで新規セッションを開いてAgentも起動(「新規セッションで Agent を起動」)、セッションを閉じる。Agentも起動する項目の名前は2026-11-10(Issue #805)。worktreeの最後のセッションでは§3.4のCloseを行う。Project Rootは最低1つ残す(§3.1)。
- 表示中でないセッションの「セッションを閉じる」を選んだら、そのセッションへ表示を切り替えてから、閉じる前の確認(§3.1)またはClose(§3.4)を出す(2026-11-20、Issue #1027)。確認は対象のセッションを表示しているときだけ出すため(§3.4)、切り替えないと隠れたままになる。
- Project Rootのセッションには見出しが無い(§5.3)ので、セッションの見出しの操作はその行の右クリックに付ける。paneの行の右クリックにも同じ操作を付ける。
- paneのID(`window.pane`の位置。位置が未着なら`%N`)は行に常時出さず、右クリックのメニューの先頭に操作ではない項目として出す。paneの行ではそのpaneのID、セッションの見出しではそのセッションのpaneのIDを出す(2026-11-09、Issue #768)。行の名前の列に残すのはメインpaneの「メイン」だけである。通知の呼び名(§11.2)は変えない。
- 表示中のセッションの行に印を付ける。Agentのいないセッションも選べる行として出す。まだ観測していないセッションを「Agent pane なし」とは表示しない(Issue #387)。

**概要の入力と状態表示 — 確定(2026-10-08)。**

- paneの「目的」(§12.7)はOverviewの該当行で直接編集し、入力箇所はここ1つに限る。
- 目的が未入力ならpaneのtitleを既定の表示として出す(2026-11-03)。titleが状態表示になるCodexのpaneでも同じに出す(2026-11-04)。
- 状態はアイコンとaccessibility labelで示し、色だけに依存しない(§5.3)。paneの応答終了とタスク完了は別表示にする。

**目的欄のクリックと編集の始め方 — 現在の推奨(2026-11-10、Issue #797)。** 目的欄はクリックでは編集に入らず、行の他の部分と同じくそのpaneへ移動する。編集は行の右クリックメニューの「目的を編集」から始め、Returnで確定、Escで取り消す。1クリックで移動して目的欄にフォーカスを残す案、ダブルクリックや右クリックで直接編集に入る案は採らなかった。

**目的と現在地の全文 — 現在の推奨(2026-11-10、Issue #812)。** 行の目的(未入力ならtitle)と現在地は1行で出し、サイドバーの幅を超えた分は切れたままにする。全文は行の右クリックメニューに、押せない項目として折り返して並べ、「目的をコピー」「現在地をコピー」で全文をコピーできるようにする。全セッションの作業概要の一覧(廃止、#672)ではなく、右クリックした1つのpaneの全文だけを出す。メニューから開くポップオーバーに出す案と、その行だけ折り返して表示する案は採らなかった。

**Projectの見出しの開閉 — 確定(2026-11-03、Issue #584)。**

- Projectの見出しは開閉でき、既定は開とする。閉じても対象のProjectから外さず、見出しだけを出す。
- 閉じたProjectにNeeds Attention(要対応(種別不明)を含む、§5.3)のpaneがあれば、件数(例「要対応 2」)をaccessibility label付きで出す。開いているときは行で見えるので出さない。
- 見出しには代表状態の記号を出さず、安定化後のpaneの状態の大分類から件数だけを数える(§5.3、Issue #438)。
- Projectごとの開閉の状態は再起動後も引き継ぐ。

**開閉の印を常に出す — 現在の推奨(2026-11-11、Issue #822)。** Projectの見出しの先頭に開閉の印(例の`⌄`。閉じているときは右向き)を、マウスを載せていなくても常に出し、押すと開閉する。macOSのサイドバーの標準では印がマウスを載せたときだけ出るため、セッションの見出しと見分けにくかった。標準の開閉の印は出さず、自前の印と二重にしない。

**見出しの行のどこを押しても開閉する — 現在の推奨(2026-11-11、Issue #826)。** Projectの見出しは、開閉の印だけでなく、名前・余白・「要対応 N」を含む行のどこを左クリックしても開閉する。右クリックでは開閉せず、上の「見出しの右クリックの割り当て」のメニューを出す。

**表示中のセッションのProjectをショートカットで閉じる・開く — 確定(2026-11-12、Issue #1000)。** ⌘←で表示中のセッションがあるProjectを閉じ、⌘→で開く(§5.4。設定画面で変えられる)。見出しを押したときと同じ開閉の状態を書き換えるので、再起動後も引き継ぐ。閉じても表示中のセッション・端末へのフォーカス・セッション移動の順は変えない(閉じたProjectのセッションも§5.4の移動順に含める)。すでに閉じているProjectを閉じる操作と、開いているProjectを開く操作は何もしない。

**サイドバーの細部 — 現在の推奨(2026-11-02、2026-11-08、2026-12-08に改定)。** サイドバーの開閉の状態と幅をウィンドウごとに持ち(§5.5)、再起動後も引き継ぐ。開閉と幅の変更は端末の幅を変え、同じsessionにattachする他の端末の表示にも響く(§4.2)。

**⌘⇧Oの動き — 確定(2026-11-08、Issue #623、Issue #672に改定)。** Overviewの左サイドバーの開閉だけを切り替える(ウィンドウが複数あるときの対象は§5.5)。

**対象とするProject — 確定(2026-10-08、Issue #372、2026-12-08に改定)。** 通知(§11.2)は、選択中に限らず登録済みの全Project(§16.1)を対象とする。Overviewは、選択中に限らずそのウィンドウの全Projectを対象とする(§5.5)。ウィンドウが1枚なら登録済みの全Projectである。

**並び順 — 確定(2026-10-08、Issue #189、2026-11-08、Issue #672に改定、2026-11-13に改定)。** Projectはユーザーが並べ替えた順とし、Project内は開いた順に固定する。Needs Attentionを先頭へ動かすことと、最終更新順の並べ替えをやめ、要対応は印と件数で示す。アプリが状態や更新で自動的に並べ替えないことは変えない。

**Projectの並べ替え — 確定(2026-11-13、ユーザーの決定)。** 2026-11-08までの「Projectは登録順に固定」を改める。

- 並べ替えは設定画面(⌘,)のProjectタブだけで行う。Overviewには並べ替えの操作も、設定画面を開く「並べ替え…」の項目も置かない。
- Projectタブの登録済みProjectの一覧は「Project」1つにまとめ、各行に名前を伏せるチェック(上の「Project名を伏せる」)を置き、同じ一覧で並べ替える。到達できないProjectもこの一覧に含め、並べ替えられる。
- 順は全ウィンドウで共通とし、各ウィンドウはその中から自分のProjectだけを並べる(現在の推奨、2026-12-08、§5.5)。
- この順を、OverviewのProjectの順、⌃Tab／⌃⇧Tabと⌘↑／⌘↓の移動の順(§5.4)、Projectタブの一覧の順のすべてに使う。
- 新しく登録したProjectは末尾に入る。登録を解除してから登録し直したProjectも末尾に入る。
- Project内のセッションの順(開いた順に固定。下の「固定する順の範囲」)は変えない。
- 並べ替えた順はProjectの登録と同じファイル(§16.1)に保存し、再起動後も引き継ぐ。
- 並べ替えはHostの設定画面でだけ行い、ClientはHostの順に従う(§20.3)。

並べ替えの操作の形は現在の推奨とする(2026-11-13、Issue #1020の実装で選んだ形)。Projectタブの一覧の各行に、名前を伏せるチェックと並べて上へ・下へのボタンを置き、押すとそのProjectを1つ上または下へ動かす。先頭の行の上へと末尾の行の下へは押せない。行のドラッグは使わない。設定画面のフォーム(`Form`の`grouped`の形)の中で行のドラッグが効くかを確かめておらず、UI確認のハーネス(`scripts/verify-app-ui.sh`)にもドラッグの操作が無いためである。到達できないProjectはOverviewに出ないので、それを挟んで動かしてもOverviewの見た目が変わらないことがある。

**固定する順の範囲 — 現在の推奨(2026-11-08)。** Project Rootのセッションを先に置き、worktreeのセッションはworktreeをActiveにした順とする(`git worktree list`の順は使わない。Inactiveに戻して再びActiveにすると末尾へ移る。消えて再び現れたworktreeは新規と同じ扱いでInactiveの末尾に入る)。この順は再起動後も保つ。同じディレクトリのセッションは開いた順、session内のpaneはtmux上の順にする。Project Rootという見出しは出さず、そのセッションはProjectの見出しの直下に置く — 確定(2026-11-08、Issue #680)。Project Rootの別枠の中を状態で並べ替えない推奨(2026-11-01、Issue #456)もこの順に含む。

**観測と表示の保持 — 確定(2026-11-08、Issue #387)。**

- paneごとに§12.2と同じ安定化(`Idle`／`Unknown`へ入る遷移を9秒保持)を掛けた状態を表示する。タスク完了表示の解除(§12.7)は生の状態で判定し、保持で遅らせない。
- 引き渡し済みの印(§3.1、§5.3)の解除 — 現在の推奨(2026-11-11、Issue #828)。`hostctl worktree open`はAgentのターンの途中(`Working`)で呼ばれるので、そのターンの`Working`では解除しない。記録の後に観測した直前の既知の状態が`Completed`か`Idle`で、`Working`に入った遷移で解除する。`Unknown`と観測なしは直前の既知の状態を保ち、`Question`／`Permission`／`Error`からの`Working`では解除しない(§12.7のタスク完了表示の解除と同じ考え方)。解除も生の状態で判定する。paneが消えたとき、Agentの不在が確定したとき、`pane_pid`が記録したときと変わったとき(tmux serverの再起動で`%N`が別のpaneへ振り直されたとき)にも記録を消す。ターンの途中で誤った`Completed`／`Idle`を観測すると、そのターンの`Working`で解除されうる(§12.7と同じ残存挙動)。逆に、`Working`を一度も観測しないまま終わった短いターンでは解除されず、印が残る。放置中に誤った`Working`を一度観測すると解除され、戻らない。アプリのpaneの中で別のtmux serverを起動し、その中のAgentが引き渡すと、そのserverの`%N`が届き、アプリのserverで同じ番号のpaneに印が付きうる(pane IDはserverごとに振られ、`pane_pid`の照合では弾けない)。
- 最終更新時刻による順序は用いないため、初回の全pane観測が揃う時点や`Unknown`から初めて状態が決まる時点を並び順に使う規則は撤回する(2026-11-08、Issue #672)。
- 観測から消えたpaneは9秒の間だけ前の状態のまま、前と同じ位置に行を保つ。その間に再び現れたpaneは初出として扱わない。
- 右クリックのメニューに出す`window.pane`の位置は、状態より最大約3秒古いことがある。位置は概要の`list-panes`から読み、状態とは別の読み取りだからである。移動先は`%N`で決めるので誤ったpaneへは移らず、これを受け入れる。

## 14. Evidence

**今のアプリには無い(2026-11-09、Issue #767)。** ユーザーの決定でEvidenceは今のところ不要とし、Viewer DrawerのEvidence、⌘⇧E(§5.4)、メニュー項目をコードから削除した。取り込み・保存・注釈は元から実装していない。本節と§5.4・§6.1のEvidenceの記述は、設計として変えずに残している。

### 14.1 責務分担

| 領域 | Agent／外部ツール | Terminal |
|---|---|---|
| スクリーンショット撮影 | 担当 | 担当しない |
| 撮影タイミング決定 | 担当 | 担当しない |
| PRへ掲載するEvidenceの選択 | 担当 | 担当しない |
| Evidence検出・取り込み | 登録可能 | 担当 |
| 表示、注釈、検索、保存 | 利用可能 | 担当 |
| Agentへのフィードバック | 受信 | 送信UIを提供 |

### 14.2 Evidence形式

v1の対象はスクリーンショットとメタ情報に限定する。

メタ情報の例:

- URL
- viewport
- browser
- 撮影時刻
- Project／worktree
- 任意の説明

画面録画、テスト結果、performance reportなどへの一般化は未確定であり、v1対象外とする。

### 14.3 注釈

Hostと各Client(作業PC、iPhone、iPad、Android)で次の注釈を付けられる(Clientでの提供時期は未確定、§20.4)。

- ピン
- 矩形範囲
- コメント

フリーハンド描画は対象外とする。

注釈は元画像を破壊せず、別データとして保持する。座標は表示サイズに依存しない正規化座標で保持する案が示されている。具体的schemaは未確定。

画像、注釈座標、コメントをAgentへ送って修正依頼できる。

### 14.4 取り込み

次の2経路に対応する。

1. 特定ディレクトリのファイル監視
2. 登録API

v1はファイル監視から開始してよい。登録APIを必須にせず、Agent SkillとTerminalを密結合しない。

### 14.5 保存

```text
Agent creates evidence in worktree
        ↓
Terminal detects/registers it
        ↓
Terminal-managed project storageへ取り込む
        ↓
MetadataをDBへ保存
        ↓
Worktree削除後も保持
```

画像本体をSQLiteへ入れず、filesystemへ保存し、DBにはpathとmetadataを保存する構成が現在の推奨である。

## 15. Storage管理

### 15.1 管理対象

Storage画面を一本化し、Projectおよびデータ種別ごとの使用容量を確認できる。

- Evidence
- Diff Review snapshots／comments
- Consultation Logs／code snapshots
- その他のTerminal履歴

### 15.2 Cleanup

少なくとも次の単位で削除できる。

- Evidence単体
- worktree単位
- Project単位
- データ種別単位
- 古いEvidenceの一括削除

### 15.3 soft limit

- 容量上限は設定可能にする。
- 上限は保存を停止するhard limitではなく、cleanupを促すsoft limitとする。
- 超過しても新しいEvidenceを保存し続ける。
- 古いデータを削除候補として表示する。
- ユーザーの明示操作なしにEvidenceを自動削除しない。

Project別上限と全体上限のどちらを必須にするか、保存期間ベースcleanupを追加するか、初期上限値はいくつかは未確定。

## 16. Project登録、clone、Git認証

### 16.1 Project登録経路

次の2経路に限定する。

#### 既存Local Repository

1. ローカルディレクトリを選択
2. Git repositoryであることを検証
3. repository rootを抽出
4. Project Rootとして登録

#### Clone Repository

1. repository URLを入力
2. clone先のローカルディレクトリを指定
3. `git clone`を実行
4. cloneされたrepository rootをProject Rootとして登録

親ディレクトリ監視によるProject自動登録／discoveryは行わない。これはworktree自動検出とは別である。

**登録の永続化 — 確定(2026-10-08)。** 登録済みProjectの一覧はApplication Support(§22.1)に保存し、
再起動を跨いで復元する(Issue #372)。一覧はユーザーが設定画面で並べ替えた順(§13)で保存し、その順を復元する。
新しく登録したProjectは末尾に入る — 確定(2026-11-13)。

**ウィンドウの分け方の復元 — 確定(2026-12-08)。** どのProjectがどのウィンドウに属するかと、ウィンドウの位置を再起動後も
復元する(§5.5)。分け方は登録済みProjectの一覧と同じファイルに保存し、分け方の記録が無い既存のファイルは全Projectが
1枚のウィンドウに属するものとして読む(保存の形は現在の推奨、Issue #1030)。

**選択中Projectの復元 — 現在の推奨。** ウィンドウごとの選択中のProjectも同じ場所に保存して復元する。

**登録解除 — 確定(2026-10-31、Issue #406)。** 登録解除の前に確認を出し、「キャンセル」「登録だけ解除」
「sessionとデータも削除して解除」の3つから選ばせる。「登録だけ解除」は一覧から外すだけで、tmux sessionと
アプリ内データ(§3.2.1の`projects/<project-id>/`)を残す。「削除して解除」は、そのProjectのtmux session
(Project RootとTask worktreeのセッションのうち、アプリが把握していて実在するもの)とアプリ内データを
削除してから一覧から外す。確認には削除するsession名を示し、session内のAgentやコマンドも終了することを
明記する。どちらの場合もrepositoryとworktreeのディスク上の内容には触れない(Gitはwrite-free)。
登録解除を放置すると、一覧から辿れないsessionとデータが残り続けるためである。

**例外: 保存データを読めなかったとき — 確定(2026-11-03)。** そのProjectの保存データ(worktreeの記録)を
読めなかったときは、「削除して解除」を選んでもアプリ内データを消さずに残す。確認にはその旨と、削除する
sessionを特定しきれない可能性があることを示す。保存データはTask worktreeのsessionを知る唯一の記録で、
消すと残ったsessionを後から辿れなくなるためである。sessionは、特定できたものだけを削除する。

**Clone Repositoryの経路 — 未確定。** 上の2経路の限定は変えず、先に既存Local Repositoryの経路だけを
実装する(2026-10-08)。Clone経路の実装時期と詳細は決まっていない。

### 16.2 Git認証

- 認証はOS、Git、SSH agent、Git Credential Manager等の既存環境へ完全委譲する。
- Terminal自身はtoken、password、SSH private keyを保存・管理しない。
- clone失敗時はGitのエラー出力をそのまま表示する。
- 専用の認証診断UIやトラブルシューティングシステムは作らない。
- 必要なら通常Terminalから原因を調査する。

## 17. Git操作方針

### 17.1 強くする閲覧機能

- status
- Commit／Base／Branch Diff
- worktree全体のシンプルなCommit Log
- commit選択からCommit Diff
- ファイル履歴
- blame
- branch、ahead／behind、未commit等の状態表示

### 17.2 GUI化しない変更操作

- commit
- push／pull
- stage／partial commit
- merge／rebase
- cherry-pick
- stash
- reset
- branch作成／削除

これらはAgentまたは通常Terminalから実行する。Project Rootからworktreeへの設定同期も同様である。

branch削除の唯一の例外がworktree Closeの後始末であり、**マージ済みbranchに限って**Closeの選択肢に含める(§3.4)。任意のbranchを選んで消せるUIは持たない。

Git graphは提供せず、シンプルなCommit Logに留める。

### 17.3 サポートするgit版数

サポート下限は**git 2.39**とする。2.39以上であれば機能制限を設けない。

Terminalはユーザーの`~/.gitconfig`に依存しない決定的な出力を得るため、各git読み取りコマンドへ形式固定用のoptionを明示する。この結果、実装上の実効下限は`git status --renames`の初出である2.18(2018-06)まで下がるが、**実行hostがMac/PCに限られる(§20.1)以上、そこまで下げる意味は無い**。macOS Command Line Toolsが配布するgitは2.39以降であり、下限を2.39に置いても現実の対象環境を落とさず、将来optionを追加する余地も残る。

下限未満を検出した場合は**警告を出すのみ**とし、動作の制限や接続の拒否は行わない(§4.3のtmuxと同じ方針)。版数を解釈できなかった場合は`Unknown`として保持し、「サポート対象」にも「対象外」にも丸めない(§12.3と同じ方針)。

ただしこの「警告のみ」は**Terminal側が能動的に拒否しないという意味であり、下限未満での動作を保証するものではない**。2.18未満では`status --renames`がoption解釈エラー(exit 129)となり、statusは部分的にではなく丸ごと失敗する。

## 18. Web／GUI確認

### 18.1 最終決定

- アプリ内Web Previewは実装しない。
- 通常URLも`localhost`も、すべてOSの外部ブラウザで開く。
- Code ViewerとDiffの`.html`／`.md`ファイルも、アプリ内では描画せずOSの既定アプリで開く(§7.3、2026-11-01 確定)。
- GUI確認はMac/PC上の外部ブラウザをAgentが操作して行う。
- Terminalアプリはbrowser、DevTools、DOM Inspector、Console、Network panelを再実装しない。
- PC画面をモバイルから操作するVNC機能は持たない。
- GUI確認結果はEvidence screenshotとしてモバイルから閲覧・注釈できる。

途中で検討されたDrawer内Web Preview案は撤回済みである。

## 19. 状態復元

### 19.1 復元単位

アプリ起動時、デバイスごとに次の状態を可能な範囲で復元する。

- Project
- worktree
- tmux session
- 選択pane
- Viewer Drawerの開閉
- Drawerの幅
- 開いていたCode／Diff／Evidence
- Diff review途中のsnapshot

Host、作業PC、iPhone、iPad、Androidの表示状態は機器ごとに完全に独立して保存する。Hostで最後に見ていた位置をClientへ同期しない。Project一覧とセッションの集合はHostが正であり(§20.3)、この独立の対象ではない。

### 19.2 復元前の再検証

前回位置をそのまま信用せず、起動時にProject／worktree／tmuxの現在状態を再取得する。

```text
Load device-local last location
        ↓
Refresh current project/worktree/session state
        ↓
Is previous worktree still Active and usable?
  ├─ Yes → restore
  └─ No  → do not restore silently
             ↓
          show candidates in same Project
```

前回worktreeがInactive、削除済み、または利用不能なら、別Projectへ勝手に移動しない。同じProject内のActive worktreeとMainを候補として表示する。

**候補の表示は、専用の画面を作らずMainを選ぶことで満たす — 確定(2026-11-02)。** 消えたworktreeは一覧から外し
(§3.2.1)、同じProjectのProject Root(Main)のセッションを選ぶ。同じProjectのActive worktreeはOverviewに、判断待ちなどの
Agent状態もOverviewに出ているので、Overviewが候補の一覧の役を果たす。候補を並べ替えて
選ばせる画面は作らない(Issue #481の実機検証)。

対象tmux sessionだけが消えている場合は、Project／worktree画面へfallbackする。sessionは自動では再作成せず、§3.3のとおりユーザーの明示操作で作り直す — 確定(2026-10-08)。

## 20. HostとClient — リモート利用の構成

### 20.1 利用形態 — 確定(2026-11-08)

2026-11-08にユーザーが示した最終的な利用形態を、この章の前提とする(メインPCのユーザーの表記は「MacbookStudio」で、
Mac Studioと解釈した)。

| 役割 | 機器 | 動かすもの |
|---|---|---|
| Host | メインPC(Mac Studio) | このアプリ(Host)。repository・worktree・tmux session・Agentはすべてここにある |
| Client | 作業PC(MacBook Pro) | このアプリ(Client。§20.5)。後回しにする(§20.8) |
| Client | iPhone、iPad、Android | モバイルクライアント(§20.6) |

- **メインPCで動かしているこのアプリを正とする。** Clientはメインを遠隔から操作する手段であり、Clientに
  実行環境を置かない。
- **作業PCとモバイルからは、Tailscale上でHostへ接続して操作する。** モバイルの接続はSSHとする(Androidを含む。§20.6、確定 2026-11-10)。作業PCの接続はSSHまたはMoshとする(§20.5)。
- **ClientはtmuxのsessionだけでなくProjectとセッションまで再現する**(§20.3)。
- **Clientでは、セッション一覧の表示、開いているセッションのコード差分(Diff)の確認、Diffへのコメントが
  できる**(§20.4)。
- **モバイルでは、コードの閲覧(Code Viewer)もできる**(§20.4、確定 2026-11-10)。

この節は、2026-10-08までに確定していた「Mac host + iPhone/iPad client」の構成を置き換える。その構成は
Androidと作業PCを扱っておらず、iOSアプリ・CloudKitによる通知中継と接続先の同期・Appleの署名を前提に
していたため、部分的な修正では要件を満たせない。置き換えた個々の決定は、各項に撤回として記す。

### 20.2 配置

```text
Host: メインPC (Mac Studio)
├─ Git repositories and worktrees
├─ tmux server (ユーザーの既定サーバ、§4.1)
├─ Claude Code / Codex / shell / dev servers
├─ AgentWorkflowTerminal (Host)
│  ├─ Host Core: Project一覧 / セッション / Agent状態と目的 / Diff snapshot / コメント
│  └─ 端末の描画 (libghostty)
└─ hostctl: SSHで呼ばれるCLI。Host Coreへの窓口 (§21.4)
        ▲
        │ Tailscale
        │  ├─ 端末:         ssh … tmux attach   または   mosh … tmux attach
        │  └─ 構造化データ: ssh … hostctl …     (常にSSH)
        ▼
Client: 作業PC (MacBook Pro)        — AgentWorkflowTerminal (Client)
Client: iPhone / iPad / Android     — モバイルクライアント
```

次の原則は、2026-11-08の見直しでも維持する。

- 実行環境はHostだけに置く。ClientにGit repository、Agent process、Dockerを複製しない(§1.1の原則8)。
  GUI動作確認をローカル環境で行うため、クラウドではなくHostを母艦とする。
- 外出先からの到達性はTailscaleへ委譲する。アプリはSSH(とMoshの外部CLI。§20.5)で接続するだけで、
  独自のリレーやNAT越え機能を持たない(§1.3)。
- Host Coreはアプリのプロセス内に置き、常駐daemonを作らない(§21.7)。構造化データをClientから取得できるのは
  Hostのアプリの起動中だけである。アプリが起動していなくてもtmux sessionとAgentは動き続け、素のSSH +
  tmux attachは使える。
- **tmuxコマンドを実行するのはHost上のプロセスだけである。** tmuxコマンドの組み立て(引数の構築と検証)と、
  その実行(hostローカルのprocess起動／SSH越しの実行)を分離し、実行ファイルの解決を伴うローカル実行の型は
  host platformに限定する。ローカル実行できない環境へ、必ず失敗するAPIを公開しない。Clientの
  `tmux attach`も、SSH／Moshで入ったHost上のシェルが実行する。
- **単一ユーザー**(§1.1の原則11)。Hostは1人の利用者のMac 1台で、Clientはその利用者の機器である。

文書化・検証するVPNの例はTailscaleだけとする(2026-10-08の確定を維持)。他のVPNを使えなくするものではない。

### 20.3 Projectとセッションの再現と、端末・構造化データの経路

**端末と構造化データは別の経路で運ぶ — 現在の推奨(2026-11-08)。**

- **端末**: Clientはセッションごとに、そのセッションのtmux sessionへ`tmux attach-session -t '=<session名>'`する。経路は
  SSHかMoshを選ぶ。
- **構造化データ**(Project一覧、セッション一覧、Overviewの目的と状態、Diff、コメント): 常にSSHでHost上の
  `hostctl`を呼んで取る(§21.4)。Moshは端末の画面だけを運び、コマンド実行やport forwardの経路を持たない
  ので、端末にMoshを選んでも構造化データはSSHで取る。端末の文字列streamから構造化データを抜き出すことは
  しない。

**Projectとセッションの再現 — 現在の推奨(2026-11-08)。**

- Project一覧、セッションの並びとラベル、セッションとtmux sessionの対応、Overviewの行(§13)は、Hostのアプリが持つものを正とし、
  Clientは`hostctl`で読む。ClientがHostのtmuxを自分で走査してセッションを組み立てることはしない。Hostと違う
  セッションの集合がClientに見えるのを防ぐためである。セッションはtmux sessionと1:1(§3.1)なので、Clientで同じセッションを
  開けば、Hostと同じsessionへattachする。
- Clientでセッションを開く操作(`+ New Task`と「新規セッション」)は、`hostctl`を通してHostにsessionを作らせる。
  session名の導出(§3.5)とsession作成時のoption(§4.2、§4.4)をHostの1か所に保つためである。作ったセッションは
  HostのOverviewにも現れる。
- Clientの`+ New Task`がProject Rootのディレクトリで新しいsessionを作ってattachするだけで、worktreeを作らず
  Agentも起動しないことは、モバイルについては2026-11-01の確定(§3.1)であり、作業PCへ当てはめるのは現在の
  推奨である。
- 表示状態(選んでいるセッション、Drawerの開閉など)は機器ごとに独立させる(§19.1)。Hostで選んだセッションにClientが
  追随することはしない。Project一覧とセッションの集合はHostが正であり、この独立の対象ではない。
- Hostのアプリが起動していないとき、`hostctl`はそのことを返す。Clientは構造化データを出せない旨を示し、
  縮退した入口として、Hostのtmuxにあるsessionのうちこのアプリのsession名の規則(§3.5)に合うものの一覧と、
  そこへの素のattachだけを提供する。この一覧はOverviewではない。上の「Clientはtmuxを走査してセッションを組み立て
  ない」の例外であり、Hostのアプリが応答するようになれば、ClientのOverviewはHostのものに戻る。縮退中の
  attachはアプリが管理するセッションとして記録しない。

**Clientから行える操作の範囲 — 現在の推奨(2026-11-10)。** 初版のClientで行えるのは、セッション一覧の表示、
セッションを開いてattachすること、新しいセッションを開くこと、コードの閲覧(モバイル)、Diffの閲覧、Diffへのコメントとその送信である。
Close(§3.4)、Active／Inactiveの切り替え(§3.2)、Projectの登録と解除(§16.1)はHostでだけ行う。Clientで
これらを行えるようにするかは未確定とする(§25)。Projectの並べ替え(§13)はHostの設定画面でだけ行い、ClientはHostの
順でProjectを表示する — 確定(2026-11-13)。§3.1の通常のセッションを閉じる操作(最後の1つ以外を閉じて
sessionを終える)をClientで行えるかも未確定とする(§25)。

### 20.4 セッション一覧・Code・Diff・コメント

**セッション一覧・Diff・コメントは2026-11-08に、モバイルのCodeは2026-11-10に、ユーザーが要件として示した — 確定。** 実現方法は現在の推奨である。

- **セッション一覧**: Overview(§13)と同じデータ — 全Project、Project Rootとタスク、セッション、pane、目的、
  状態 — をClientに出す。並び順と状態の安定化(§12.2)はHostで計算したものをそのまま使い、Clientで
  計算し直さない。同じ瞬間にHostとClientで並びや色が食い違うのを防ぐためである(§5.3と同じ理由)。
- **Code**: ファイル一覧、本文、検索はHostが読み、Clientはその結果を受け取って表示する。モバイルの初版はファイル一覧・本文・検索とし、履歴とblameは次の段階とする(現在の推奨、2026-11-10)。
- **Diff**: base branchと範囲の決定(§9.1)とsnapshotの作成(§9.3)はHostが行い、Clientはその結果を受け取って
  表示する。
- **snapshotとコメントはHostが持つ。** Clientで書いたコメントはHost上のsnapshotに付き、HostのDrawerや
  別のClientからも見える。Refreshが新しいsnapshotを作ること、コメントを新しいsnapshotへ推測で移さないこと
  (§9.3)はClientでも同じである。
- **送信の可否はHostが判定する。** Clientの「送信」はHostへの依頼であり、Hostが送信の時点で§9.2.2の判定と
  §9.2.1の注入を行う。§9.2.2の「許可集合を1箇所で定義し、UIと送信経路で別々に判定しない」を、Clientまで
  含めて守るためである。Clientの送信ボタンの有効・無効は、Hostから受け取った判定を表示するだけとする。

Evidence、Ask Agent(Consultation)をClientで提供するかと、作業PCのClientでCode ViewerとFile Browserを提供するかは
未確定とする(§25)。

### 20.5 作業PC(MacBook Pro)のClient — 現在の推奨(2026-11-08)

**作業PCのClientは後回しとし、着手の時期は決めない — 確定(2026-11-10、§20.8)。** 以下は着手するときの現在の推奨である。

- 同じmacOSアプリを、Hostではなく**Client**として動かす。HostとClientのどちらで動くかは起動時の設定で選ぶ。
  1つのプロセスがHostとClientを兼ねるか(作業PCが自分のProjectのHostにもなるか)は未確定とする(§25)。
- 端末はHostと同じlibghostty(§21.5)で描く。surfaceで起動するコマンドを、ローカルの`tmux attach`ではなく
  `ssh -t <host> tmux attach-session -t '=<session名>'`、または`mosh <host> -- tmux attach-session -t
  '=<session名>'`にする。描画・IME・選択の品質は、Gate 1で確かめた同じrendererのものになる。
- `ssh`と`mosh`は、作業PCにある外部CLIを使う。鍵、`~/.ssh/config`、ssh-agent、`known_hosts`はユーザーの
  環境に委ね、アプリは保持しない(Git認証の委譲(§16.2)と同じ線引き)。Moshを外部CLIとして呼ぶのは、tmuxや
  gitを外部CLIとして呼ぶのと同じ扱いであり、Moshをアプリへ組み込まない方針(§23)に反しない。
- Moshを使う場合は、Hostに`mosh-server`が入っていて、tailnet上でMoshのUDPが通る必要がある。
- セッションの数だけSSH接続が要る。接続の多重化(`ControlMaster`)を使うかはユーザーの`~/.ssh/config`に委ねる。
- Moshを通したときに失われる端末機能(色・クリップボード・リンク・マウスなど)は未計測であり、Gate 2で測る。

### 20.6 モバイルクライアント(iPad、iPhone、Android)

2026-11-08までのモバイルの検討は、その後のアプリの変更に合わなくなったので、2026-11-10に取り下げ、その時点のコードを基準に作り直した(Issue #788)。

**目的 — 確定(2026-11-10)。** モバイルの主目的は、PCと同等のターミナル操作ができることである。CodeとDiffを見られることも利点の一つであり、機能に含める。モバイルの中ではiPadを優先する(§20.8)。

**表示の原則 — 確定(維持)。**

- 同じtmux session、同じAgent TUIをそのまま表示する。Claude出力を解析した独自Chat UIには変換しない。
- Agent専用の操作ボタンではなく、汎用のTerminal補助キーバーを持つ。

**実装の形 — 確定(2026-11-10)。**

- iOS／iPadOSとAndroidはネイティブで別々に実装する。1つのコードベースで作る案は取り下げる。
- 接続はTailscale上のSSHで進める。AndroidもTailscaleを使う。
- Moshは、運用してSSHの接続性が悪ければ検討する。Moshの実装をアプリへ取り込むとGPL系のコードが§23と衝突するので、検討するときは方法から決める。

**iOS／iPadOSの端末部品 — 確定(2026-11-10、Gate 2のiPadの計測による)。** SwiftTermを使う。iPadの実機(iPadOS 27.0.1、SwiftTerm 1.99.3)で、表示幅・true color・Agent TUIの表示、Esc・Ctrl・矢印、タッチ・トラックパッド、貼り付けは手を入れずに通った(計測は`Spikes/gate2-ipad/README.md`、Issue #789)。そのままでは足りない次の2つは、アプリ側で手当てする。

- **日本語の変換中の文字**: SwiftTermはmarked textを保持するが描かず、派生クラスからも上書きできない。SwiftTermには手を入れず、アプリに端末とは別の入力欄を設け、変換はそこで行い、確定した文字だけを端末へ送る。入力欄の動きは次のとおり — 確定(2026-11-11、Issue #807)。
  - 送る時点: 変換を確定するたびに、その文字を端末へ送る(改行は付けない)。入力欄が空のときのReturnは、端末へEnterを送る。
  - 欄の出し方: 補助キーバーのボタンと外付けキーボードのショートカットで開閉する。閉じている間は、端末が直接キーを受ける。
  - 欄が開いている間のEsc・Ctrl・矢印: 変換中はIMEが使い、変換していないときは端末へ送る。
- **外付けキーボードのOptionの組み合わせ**: Option+矢印が届かず、Option+Shift+文字のShiftが落ちる。アプリ側で、macOSのアプリと同じバイト列を送るよう直す。⌘の組み合わせは端末へ送らず、アプリのショートカットに使う。

手当てが成り立たない場合の次の候補は、libghosttyをiOSでも使う案と、`libghostty-vt`と自前の描画である(§24)。

**iOS／iPadOSのSSHライブラリと置き場所 — 確定(2026-11-11、Issue #806)。** SSHはCitadelを使わず、SwiftNIO SSH(`apple/swift-nio-ssh`)を直接使う。Citadel 0.12.1はSSHの中核に個人のフォーク`Wellz26/swift-nio-ssh`を使い、pty-reqとexecを組み合わせる公開APIも無いためである。iPadのアプリはリポジトリ直下の`iOS/`に置く。XcodeGenの`project.yml`を追跡し、生成した`.xcodeproj`は追跡しない。lintとformatの対象にし、CIでは既存のジョブの段としてiOSのビルドを足す。

**配布 — 確定(2026-11-10。直接インストールとv1の配布対象は2026-10-08の確定を維持)。** iOS／iPadOSアプリは、XcodeからDevelopment署名で実機へ直接インストールし、TestFlight／App Storeでの配布とApp Store審査はv1の対象外とする。当面はApple Developer Programに加入せず、無料のPersonal Teamで署名する。Personal Teamのprofileは7日で切れ、Push通知の機能も使えないとされる(どちらも二次情報で、Gate 2で確かめる)。切れたらMacから入れ直す。加入するかは、Push通知(§20.8)に着手するときに改めて決める。

**接続鍵 — iOSは2026-10-08の確定を維持し、Androidにも同じ線引きを当てはめる(Androidは現在の推奨)。**

- 鍵は機器で生成し、機器の外へ出さない。機器ごとに鍵を1つ生成し、OSの鍵の保管場所(iOSはKeychainの
  この機器限り(ThisDeviceOnly)、AndroidはKeystore)に保持する。秘密鍵の取り込み・書き出しや、複数の鍵を
  扱う機能は作らない(§1.3)。アプリは公開鍵を表示するだけで、Hostの`authorized_keys`への登録は利用者が行う。
- 接続先は各機器で1度入力する(現在の推奨)。鍵と`known_hosts`は同期しない。
- Tailscale SSH(tailnetの認証で接続し、鍵を要らなくする機能)を使えるかは未検証であり、候補に留める(§25)。

**対応OSの初期version。** iOS／iPadOS 17以上(2026-10-08の確定を維持。`AgentWorkflowTerminal/`のplatforms指定と一致させる)。Androidの下限は未確定とする(§25)。

**実現方法 — 現在の推奨(2026-11-10)。**

| 項目 | 現在の推奨 | 補足 |
|---|---|---|
| iOS／iPadOSのUI | SwiftUI | `TerminalCore`の型を使える |
| AndroidのUI | Kotlin | Android着手時に部品と合わせて確かめる |
| iOS／iPadOSの端末部品 | SwiftTerm(**確定**、上記) | MIT。marked textは保持するが描画しない(1.99.3。Gate 2で確認)ので、日本語は別の入力欄で受ける |
| iOS／iPadOSのSSH | SwiftNIO SSH(**確定**、上記) | Apache-2.0。Gate 2のiPadで公開鍵認証・host keyの確認・PTY・window-changeが動いたのはCitadel 0.12.1(MIT)経由で、直接使う形は計測していない。Citadelは、SSHの中核に個人のフォーク`Wellz26/swift-nio-ssh`を使い、pty-reqとexecを組み合わせる公開APIが無いので採らない |
| Androidの端末部品とSSH | connectbot/termlib と cbssh | どちらもApache-2.0。termlibは採用例が少なくIMEの記載が無いので、Android着手時に再評価する |
| CodeとDiffの表示 | `hostctl`のJSONを各OSのネイティブ画面で表示する | HostにHTTPを開かず、認証をSSHに一本化する。`DiffViewerModel`などの一部はiPadへ流用できる(Gitの取得部分は置き換える) |
| 再接続 | 前面に戻ったら自動で再接続し、同じsessionへattachし直す | sessionはtmuxが保つ。モバイルOSはバックグラウンドのアプリの通信を止める |
| iPadの配置 | 左にOverview、中央に端末、右にViewer。狭い分割表示ではsheetで開く | Overviewは閉じて端末を広くできる |
| スマートフォンの配置 | Overview、端末、Viewerを全画面で切り替える。Diffは1列で、コメントは行をタップして入力する | §6のFullscreen sheet |
| キー入力 | 外付けキーボードはPCと同じショートカット。画面にはEsc、Ctrl、Tab、矢印の補助キーバーを出す | 補助キーバーの例は下記 |
| Tailscaleの自動接続 | iOSはVPN On Demandで`*.ts.net`への接続時に接続する | Hostは`ts.net`の名前で指定する |
| HostのSSH | macOSの通常のSSHサーバー | |
| Androidの配布と下限 | APKの直接インストール。下限は手持ちの機器に合わせ、仮にAndroid 12以上とする | 正式には§25 |

補助キーバー例:

```text
[Esc] [Ctrl] [Alt] [Tab] [↑] [↓] [←] [→] [...]
```

**「PCと同等」の範囲 — 現在の推奨(2026-11-10)。** 2026-11-10時点のmacOSのアプリの機能を基準にする。

| 区分 | 機能 |
|---|---|
| モバイルへ移す | Overviewとセッション・Projectの切り替え、ショートカット、日本語IME、マウス・トラックパッド、スクロール、コピー・貼り付け、URLを開く、CodeとDiffの開閉、Diffコメントの送信 |
| モバイルでは不要 | ⌘Spaceの前面化、Macのファイルをドロップしてパスを送る操作 |
| macOSのアプリにも無い | アプリからのpane分割・ズーム(tmuxのキー操作でそのまま使える)、端末内検索、画像の添付 |

モバイルクライアントのTerminal描画方式は、macOS版と共通であることを要求しない(§21.5の確定)。

### 20.7 複数のClientの同時接続

同じsessionを、Host・作業PC・モバイルから同時に表示・操作できる。入力の排他制御は設けない(§4.2の確定を維持)。

**画面サイズ — 現在の推奨(2026-11-10)。** §4.2で確定した`window-size smallest`を維持し、モバイルはアプリが裏へ回ったらdetachする。`smallest`ならiPadで全内容が見える。iPadの接続中はHostのwindowも縮むが、detachすれば元の大きさへ戻る。

`attach-session -f ignore-size`は採らない。tmux 3.8で、200x50のクライアントがattachしている`smallest`のsessionへ40x10のクライアントを`-f ignore-size`でattachしてもwindowが200x49のまま変わらないことを計測した(flagなしでは40x9に縮んだ。2026-11-08、隔離socket)。この場合モバイルは自分の画面より大きいwindowを見ることになり、はみ出す。iPadの実機(tmux 3.8)では、接続中にwindowが191×63から180×53へ縮み、切断すると戻ることを確かめた(Gate 2、2026-11-10)。サポート下限の3.4での挙動は未計測である。

### 20.8 導入順序 — 確定(2026-11-10)

2026-11-09に確定した「`hostctl`と作業PCのClient、モバイル、Push通知」の順序は撤回する。今のHostはメインPCだけであり、
よく使う機器はiPadだからである。2026-09-07に確定した「通知を先、遠隔操作を後」とモバイル初版の通知の利用条件も、撤回したままとする。

新しい順序は次のとおりとする。

1. iPad。
2. iPhone。
3. Android。
4. モバイルへのPush通知。経路は未確定である(§11.2)。

作業PCのClient(§20.5)は後回しとし、着手の時期は決めない。`hostctl`の拡張(§21.4)は、モバイルのOverviewとViewerに合わせて進める。

初期段階では、外部の端末アプリからSSHまたはMoshでHostへ接続し、tmuxへattachする使い方をいつでも利用できる。

## 21. 現在の推奨技術アーキテクチャ

> この章は**確定仕様ではなく、PoC通過を条件とする現在の第一候補**である。ただし章内で明示的に**確定**と記した項目(§21.5のrenderer方針とlibghosttyの版数固定)は除く。

### 21.1 推奨構成

| 領域 | 現在の推奨 |
|---|---|
| 言語 | Swift 6 |
| UI | SwiftUI + 必要最小限のAppKit／UIKit |
| Terminal core (macOS) | libghostty C API(完全版)。採用は**確定**(Gate 1通過、§21.5) |
| Terminal core (モバイル) | iOS／iPadOSはSwiftTerm(**確定**、2026-11-10。日本語の入力欄とOptionの組み合わせはアプリ側で手当てする。§20.6)。AndroidはAndroid着手時に再評価する(§20.6)。libghostty(完全版)への依存は要求しない(制約自体は**確定**、§21.5) |
| Terminal abstraction | `TerminalRenderer` protocolでrenderer依存を隔離し、platformごとに実装を差し替える |
| Multiplexer | tmux CLIを外部processとして操作 |
| Git | git CLIを外部processとして操作 |
| Remote terminal | モバイルはTailscale上のアプリ内のSSH(**確定**、§20.6)。作業PCのClientは`ssh`／`mosh`の外部CLIをlibghosttyのsurfaceで起動する(§20.5) |
| モバイルクライアントの実装技術 | iOS／iPadOSとAndroidをネイティブで別々に作る(**確定**、§20.6)。部品は§20.6の表のとおり |
| Local DB | SQLite + GRDB.swift |
| Large binary storage | filesystem |
| Search | ripgrep CLI |
| Code Viewer | TextKit／SwiftUIベースのread-only viewer |
| Syntax highlighting (macOS) | 同梱するhighlight.js（BSD-3）をJavaScriptCoreで直接呼ぶ。採用は**確定**（2026-11-09、Issue #751。HighlighterSwiftの採用を置き換え。SwiftPMの`Bundle.module`は`.app`直下とビルド時の絶対パスしか探さず、`.app`直下は署名できないため、ビルド後に`.build`が残らないアプリでは`fatalError`で落ちる）。リソースは`Contents/Resources`に置く。JavaScriptCoreで動くため、上限を超える本文はハイライトせず素で表示する |
| Syntax highlight | v1は軽量実装。必要なら後でTree-sitter |
| Clientの構造化データ | SSHでHost上の`hostctl`を呼ぶ(§21.4) |

### 21.2 推奨全体図

```text
                   Host: Mac Studio
┌────────────────────────────────────────────────────────┐
│ Swift 6 / SwiftUI App                                  │
│                                                        │
│ ┌──────────────────┐  ┌──────────────────────────────┐ │
│ │ TerminalRenderer │  │ Viewer Drawer                │ │
│ │ └─ libghostty    │  │ Code / Diff / Evidence      │ │
│ └────────┬─────────┘  └──────────────────────────────┘ │
│          │ PTY                                           │
│          ▼                                               │
│        tmux CLI                                          │
│          │                                               │
│   Agent / shell / test                                   │
│                                                        │
│ Host Core                                              │
│ ├─ Project / Worktree manager                          │
│ ├─ TmuxAdapter                                         │
│ ├─ AgentAdapters                                       │
│ ├─ Git reader                                          │
│ ├─ File watcher                                        │
│ ├─ Evidence manager                                    │
│ ├─ Search adapter                                      │
│ ├─ hostctl endpoint (§21.4)                            │
│ └─ SQLite + GRDB / filesystem                          │
└───────────────────────────┬────────────────────────────┘
                            │ Tailscale
                            │ terminal: SSH / Mosh   data: SSH -> hostctl
               ┌────────────┴─────────────────┐
               ▼                              ▼
┌───────────────────────────┐  ┌───────────────────────────┐
│ Work PC (MacBook Pro)     │  │ iPad / iPhone / Android   │
│ same macOS app (Client)   │  │ native app per OS         │
│ ├─ libghostty             │  │ ├─ renderer (per OS)      │
│ │  └─ ssh / mosh attach   │  │ ├─ SSH                    │
│ ├─ session list / Diff    │  │ ├─ list / Code / Diff     │
│ └─ device-local UI state  │  │ └─ device-local UI state  │
└───────────────────────────┘  └───────────────────────────┘
```

図中のlibghostty(完全版)はmacOSのアプリ(HostとClient)だけに置く。モバイルクライアントのTerminal rendererは未確定であり、macOS版と同一である必要はない(§21.5)。

### 21.3 tmuxとgitをCLIで扱う理由

- source codeをアプリへコピーしない。
- ユーザーがTerminalで使う実体と、アプリが観測する実体を一致させる。
- tmux／gitのversion差をAdapter境界で吸収できる。
- libgit2等との挙動差を避ける。
- ライセンスおよび更新責任の境界を明確にする。

### 21.4 hostctl — 現在の推奨

Terminal画面と構造化データを同じ文字列streamから無理に抽出しない(§20.3)。

```text
Client
├─ 端末:         セッションごとに  ssh -t <host> tmux attach …  /  mosh <host> -- tmux attach …
└─ 構造化データ: ssh <host> hostctl <command>
                   └─ hostctl ── Host内のローカルsocket ── Hostのアプリ(Host Core)
```

- `hostctl`はHostに置く小さなCLIで、SSHのコマンド実行で呼ばれ、結果をJSON Lines等で返す。SSHが認証、
  暗号化、host verificationを担う。
- `hostctl`自身は状態を持たず、起動中のHostのアプリ(Host Core)へ、Host内に閉じたローカルsocketで問い合わせる。
  Agent状態の安定化(§12.2)や画面の変化の履歴(§12.4.2)は継続して観測しないと得られないので、`hostctl`が
  呼ばれるたびにtmuxやgitを読み直して代わりに計算することはしない。アプリが起動していなければ、そのことを
  返す(§20.3)。
- `worktree open --directory <worktree>` — 確定(2026-11-08、§3.1)。Host上のAgent専用で、Clientの操作には含めない。その場でworktreeを再スキャンし、登録済みProjectのworktreeだけを受け付ける(Project Rootは受け付けない)。InactiveならActiveにし、表示を切り替えずにtmux sessionを作って、session名とProjectのAgentの起動コマンドを返す。既にセッションがあるときは作らずにその旨を返す。
- `worktree open`の`--from-pane <pane>` — 現在の推奨(2026-11-11、Issue #828)。任意の引数で、呼び出し元のtmux pane(`%`と10進数字)を渡す。要求のJSONでは任意の項目`fromPane`とし、無ければ省く(versionは1のまま)。形式が違えば、引数ならexit 2、要求なら`invalid_request`で拒否する。アプリはセッションを新しく作れたときだけ、そのpaneを引き渡し済みとして記録する(§3.1)。この引数を知らない古い`hostctl`は、要求を送る前にexit 2で拒否する(実測)。Skill Pluginはそのときだけ`--from-pane`を外して1回呼び直すので、古いアプリでも引き渡しは失敗せず、印が付かないだけになる。
- `worktree open`の`--purpose <text>` — 現在の推奨(2026-11-11、Issue #837)。任意の引数で、新しいセッションの目的(§3.1、§12.7)を渡す。要求のJSONでは任意の項目`purpose`(文字列)とし、無ければ省く(versionは1のまま)。`hostctl`は値の中身を検査せず、引数の共通の検査(空でない・`--`で始まらない)だけを行う — 中身を理由にexit 2を返すと、Skill Pluginが「`--purpose`を知らない古い`hostctl`」と読んで目的を外して呼び直すためである。アプリは、§12.7の目的の書き込みと同じ検査(1行、Unicodeの制御文字・行区切り・段落区切りを含まない、末尾が`;`でない、UTF-8で1024バイト以下)をセッションを作る前に行い、通らなければ`invalid_request`で拒否する。見えない文字(default-ignorableと空白)だけの値は、手入力と同じく未設定として扱い、拒否せず何も書かない。セッションを新しく作ったときだけ、その`=<session>:`のpaneの`@awt_purpose`に書く。作った後の書き込みの失敗は応答を失敗にせず、診断用のログに残す(目的は表示だけで、セッションは既にあるため)。既存のセッションを返すときは書かない。Skill Pluginはアプリより先に、アプリの拒否する値に加えて、`--prompt`と同じ空白だけの値・backslash・`-`始まりを拒否し、通らなければexit 2でセッションを作らない。空白以外の見えない文字(U+200Bなど)だけの値は通し、アプリで書かれない。この引数を知らない古い`hostctl`(#828の前後どちらの版も)は、要求を送る前にexit 2で拒否する(実測)。Skill Pluginはexit 2のたびに、`--purpose`、`--from-pane`の順に外して呼び直すので、二重には開かない。`purpose`を知らない古いアプリは、未知の項目を無視して開き、目的を書かない(実測)。
- `project check --directory <dir>` — 現在の推奨(2026-11-11、Issue #819。問い合わせを足すこと自体は§3.1で確定)。Host上のAgent専用の読み取り専用の問い合わせで、Clientの操作には含めない。要求のJSONは`{"command":"project.check","directory":…,"version":1}`(versionは1のまま)。アプリは`worktree open`が登録を確かめるのと同じ条件(ディレクトリから解決したProjectが登録済みで、利用可能)で判定し、満たせば`{"ok":true,"registered":true,"version":1}`を返してexit 0で終わる。満たさなければ`worktree open`と同じ失敗(`not_registered`／`unreachable`／`invalid_request`)を返してexit 1で終わる。Project Rootのサブディレクトリも受け付ける。再スキャン・Active化・セッションの作成はせず、`worktree open`の待ち行列にも並べない(SessionStart hookの時間の上限の中で答えるため)。`hostctl`の待ち時間は5秒とする。アプリが起動していなければexit 69、時間切れはexit 74で終わる。この問い合わせを知らない古い`hostctl`はexit 2で、古いアプリは`invalid_request`で拒否する。Skill Pluginの`handoff.sh --check`はカレントディレクトリでこれを呼び、exit 0のときだけ使えると判定する(それ以外は69)。`--from-pane`／`--purpose`と違い、古い版へ落として呼び直さない。
- `hostctl`の接続先のsocketは`--socket <path>`、無ければ環境変数`AWT_HOSTCTL_SOCKET`で渡す。どちらも無ければexit 2で終わる。Hostのアプリはtmuxのglobal環境へ`AWT_HOSTCTL_SOCKET`と、バンドル内の実行ファイルがあれば`AWT_HOSTCTL`(`hostctl`のパス)を設定する。
- 提供する操作の候補: Project・セッション・Overviewの行の一覧と変化の購読(stream)、セッションの作成、Diff snapshotの
  作成と取得、コメントの追加と送信の依頼、ファイル一覧・本文・検索(モバイルのCode。§20.4)。
- 今の接続先はHostのアプリがtmuxのglobal環境へ渡しているので、SSHのコマンド実行から呼ぶときの接続先の解決は別に決める(Gate 4)。Diff snapshotとコメントは今は`DiffViewerModel`のメモリにあり、Host Coreへ移す必要がある(§20.4)。
- 1つのSSH接続の中で端末と構造化データのchannelを分けるか、別々の接続にするかはClientの実装に任せる。
- protocol、versioning、権限(登録済みProjectの外へ出ない境界)、再接続とcursorは未確定であり、Gate 4で検証する。

### 21.5 libghostty隔離とplatformごとのrenderer

**確定**: macOS版の`TerminalRenderer`にlibghostty(完全版)を採用する。

**確定**: libghostty(完全版)の採用対象はmacOS版のみとする。モバイルクライアント(iPhone、iPad、Android)のTerminal rendererはmacOS版と共通であることを要求せず、実現可能なものを採用する(2026-11-08にAndroidが対象に加わり、モバイル全体に当てはめる)。作業PCのClient(§20.5)はmacOSのアプリなので、libghosttyを使う。

根拠: 2026-08-31時点の調査で、ghostty upstreamはv1.3.1以降、iOSを完全版ビルド(GhosttyKit)の対象から除外している。iOS向けに提供されるのはVTパーサのみを含む`libghostty-vt`であり、描画層は含まれない。macOS版の採用はGate 1の通過(2026-08-31、§24)を根拠とする。

アプリ全体をlibghostty APIへ直接依存させず、`TerminalRenderer` protocolでrendererを隔離する方針は維持する。

**確定**: surface内のプロセスが終了したあとsurfaceを作り直すかどうかは、**上位レイヤが決める**。`TerminalRenderer`は終了を状態(`exited`)として公開し`restart`を提供するだけで、自動では作り直さない。

根拠: libghostty v1.3.1には同じsurfaceでコマンドを再実行するAPIが無く、再接続はsurfaceを破棄して作り直すしかない(Gate 1申し送り#6)。一方、detachによる終了とユーザーが意図した終了をrendererは区別できない。自動で作り直すと、意図して終えたsessionを復活させてしまう。tmux sessionの存否を見て自動再attachするかどうかの判断は上位レイヤ(§3のworktreeライフサイクル)に属する。

**確定**: surfaceの**生成失敗**は異常系ではなく、遅延生成とリトライで扱う。リトライはrenderer実装体の内部責務とし、上位レイヤへ漏らさない。

根拠: ディスプレイスリープ中は`ghostty_surface_new`自体が失敗する(Gate 1申し送り#7)。これは「フタを閉じたままエージェントを走らせ続ける」という§4.2の想定運用で正常に起きる。ディスプレイの電源状態は上位レイヤの関心事ではなく、`start`の成功／失敗としても表現できない。リトライ回数に上限は設けない。

```text
TerminalRenderer
├─ GhosttyRenderer            # macOS、確定(Gate 1通過)
└─ iOS／iPadOSのrenderer      # SwiftTerm、確定(2026-11-10、§20.6)
```

AndroidはSwiftで作らない(§20.6)ので、`TerminalRenderer` protocolはSwiftの側の境界に留まり、Android側はその技術の中で同じ隔離を行う。

**確定(2026-10-08)**: libghosttyは`App/ghostty-ref`に記したtag(現在`v1.3.1`)へ固定し、upstreamへ自動では
追随しない。事前ビルドした`GhosttyKit.xcframework`をGitHub Release assetとして配布し、`App/ghostty-kit.sha256`で
照合してから使う(`scripts/fetch-ghostty.sh`)。版数を上げるときは、ref更新担当者が`App/ghostty-ref`を書き換え、
`scripts/build-ghostty.sh` → `scripts/wf-ghostty-publish.sh` → 更新されたsha256を含むPR、の順で進める。
Gate 1を通過した版数から黙ってずれないこと、CIがxcframeworkを自前ビルドしないことを優先した結果である。

### 21.6 端末設定ファイルの経路

**この節は実装済みの事実の記録であり、§21章の状態(現在の推奨)を変えるものではない。**

macOS版の端末設定は`${XDG_CONFIG_HOME:-$HOME/.config}/agent-workflow-terminal/config`から読む。書式はghosttyの設定構文で、ファイルが無ければ何も読まない(このファイルより先に、§4.4の製品既定をアプリが読み込ませる)。`ghostty_config_load_file`で1プロセスにつき1回だけ読み込む(libghosttyの設定はプロセス全体で共有されるため、§21.5のrenderer隔離の内側で完結する)。

**`ghostty_config_load_default_files`は呼ばない。** vendored libghostty v1.3.1の実体(`src/config/Config.zig`の`loadDefaultFiles`、`src/config/file_load.zig`)では、これがmacOSで読むのは次の4経路である。

1. `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config`(v1.3.0未満の旧名)
2. 同`.../ghostty/config.ghostty`(v1.3.1の推奨名)
3. `~/Library/Application Support/<bundle_id>/config`(旧名)
4. 同`.../config.ghostty`(推奨名)

呼ばない理由は3つ。

- 3と4の`bundle_id`はlibghosttyのコンパイル時定数`com.mitchellh.ghostty`(`src/build_config.zig`)であり、**実行中のアプリのbundle idではない**。つまりこの経路は本物のGhostty.appの設定ディレクトリを読む。ユーザーがGhostty本体向けに書いた設定が別アプリであるこの端末へ黙って効くのは驚き最小に反する。さらにこのapp support経路は**環境変数では隔離できない**。`NSSearchPathForDirectoriesInDomains`は`$HOME`を見ないため、`env -i HOME=<偽home>`で呼んでも実ユーザーの`~/Library/Application Support/com.mitchellh.ghostty/`の設定が読み込まれることを実測で確認している(偽home側に置いた値ではなく実ユーザー設定のthemeとfont-sizeが効いた)。
- §4.4は履歴の上限を「Terminalが製品既定として明示し、ユーザーの`~/.tmux.conf`やghostty設定任せにしない」と決めている。default filesを読むと`scrollback-limit`が別アプリ向けのファイルから黙って上書きされうる。
- Ghostty自身のタブ/pane操作のkeybindが、独自のセッション/pane操作を持つこの端末の中へそのまま入る。

アプリ固有の名前を持つことで、1と2のどちらが「ユーザーのghostty設定」なのかという版数依存の曖昧さも消える。

### 21.7 採用しない／後回しの候補

| 候補 | 状態 | 理由 |
|---|---|---|
| iOSでの完全版libghostty(GhosttyKit) | 対象外 | upstreamがv1.3.1以降、iOSを完全版ビルドの対象から除外(2026-08-31確認)。iOS向けは`libghostty-vt`のみ提供される |
| Rust Core + Swift UI | 次点、未採用 | Swift + Rust + libghostty側Zig/Cの多言語構成が初期段階では過剰 |
| Tauri + xterm.js | 未採用 | UI開発は速いが、最重要のTerminal品質目標で第一候補に劣る可能性 |
| libgit2 | v1不採用 | 実Gitとの挙動差と依存増を避ける |
| 独自Remote Terminal protocol | 不採用 | SSH + tmuxで代替できる |
| ブラウザで開くWeb端末(WebSocket等で端末を運ぶClient) | 不採用 | 端末をSSH／Mosh以外の独自の経路で運ぶことになり、独自Remote Terminal protocolの不採用(§1.3)と、SSHまたはMoshで接続するという要件(§20.1)に反する |
| Moshの組み込み | 回避(モバイルはSSHで進める) | copyleftの実装をアプリへ取り込まない。作業PCのClientは外部CLIとして呼ぶ(§20.5)。モバイルは運用してSSHの接続性が悪ければ検討する(§20.6) |
| 1つのコードベースのモバイルクライアント(Flutter等) | 取り下げ(2026-11-10) | OSごとのネイティブ実装を確定した(§20.6)。端末の品質を優先し、UIを2回作ることは許容する |
| Tree-sitter | v1不採用 | read-only Code Viewerに対して初期スコープが大きい。言語ごとにC依存を個別に足すことになり、§7.3の「v1でEditor engineを作らない」に対して過剰 |
| 独立Host Core daemon(launchd常駐) | 不採用 | Host Coreはアプリプロセス内に置く。構造化データ提供はHostのアプリの起動中のみで十分とし(§20.2)、プロセス間通信の複雑さを避ける。`hostctl`はアプリへ問い合わせるだけの窓口で、常駐しない(§21.4) |

## 22. Local data architecture

### 22.1 現在の推奨データ配置

```text
Application Support/
└─ AgentWorkflowTerminal/
   ├─ app.sqlite
   └─ projects/
      └─ <project-id>/
         ├─ evidence/
         └─ snapshots/
            ├─ diff-reviews/
            └─ consultations/
```

**Application Support上の正式path — 確定(2026-10-08)。** アプリのデータは
`~/Library/Application Support/AgentWorkflowTerminal/`に置き、Project別のデータは`projects/<project-id>/`配下に
置く。§3.2.1の暫定JSON(`projects/<project-id>/worktree-inventory.json`)が既にこの配置で動いている。
決めたのはディレクトリの位置だけで、その下のDB・ファイル構成は上の図を含めて現在の推奨に留まる。

SQLite候補テーブル:

- `projects`
- `worktrees`
- `tmux_sessions`
- `device_ui_states`
- `consultations`
- `diff_reviews`
- `review_comments`
- `evidence_metadata`
- `evidence_annotations`
- `agent_events`
- `settings`

これは論理候補であり、schema、migration、ID、foreign key、retentionは未確定。

SQLite + GRDBが正式採用になるまでの間、§3.2.1のworktree Active/Inactiveのように再起動を跨いで
復元する必要がある状態は、Application Support配下のJSONファイルへ暫定的に保存する。GRDB採用時に
移行する前提の暫定措置であり、この暫定保存をもってschemaやmigrationの方針を決めたことにはしない。

なお`device_ui_states`はHost自身のUI stateを保存する用途とする。Client(作業PC、iPhone、iPad、Android)のUI stateは§19の端末独立原則に従い各機器のローカル保存とし、HostのDBへは同期しない。Project一覧・セッション・Diff snapshot・コメントはHostが持つ(§20.3、§20.4)。

### 22.2 保存原則

- 画像本体や大きなsnapshotはfilesystemへ置く。
- SQLiteにはmetadata、path、関連ID、状態を保存する。
- device UI stateは端末ごとに分離する。
- Project／worktreeの外部実体をDBだけで信用せず、起動時に再検証する。
- worktree削除とTerminal履歴削除を連動させない。

## 23. OSS／ライセンス方針

> この節は法的助言ではない。実際の配布前に、採用する固定versionと全transitive dependencyを再確認する。

### 23.1 現在の推奨ポリシー

- MIT、BSD、ISC、Apache-2.0等のpermissive licenseを原則許可する。
- GPL、LGPL、AGPL、unknown licenseは原則不採用とし、例外承認制にする。
- 依存追加時とCIでlicense scanを実施する。
- source、binary、font、icon、grammar、sample assetを別々に監査する。
- license text、copyright notice、NOTICE等の配布要件をThird-Party Noticesへ反映する。
- 依存versionを固定し、releaseごとにSBOM／license reportを生成する。
- 既存プロジェクトのコードを「参考」と称してコピーしない。必要な場合は正規dependencyとして利用するか、clean-roomで実装する。

このポリシー自体は会話で推奨されたものであり、プロジェクトの正式採用決定は未確定である。

ただし**本体のlicenseはMITで確定**とする(repositoryの`LICENSE`ファイルと一致)。

### 23.2 主要候補の確認結果

| Component | 2026-08-31時点で確認したlicense | 方針 |
|---|---|---|
| [Ghostty / libghostty](https://github.com/ghostty-org/ghostty/blob/main/LICENSE) | MIT | macOS版で採用(確定、§21.5)。iOSの完全版は対象外。固定commit／配布物の依存も再監査 |
| [libghostty-vt](https://github.com/ghostty-org/ghostty/blob/main/LICENSE) | MIT(Ghostty本体と同一repository) | SwiftTermが不成立のときの候補。VTパーサのみで描画層を含まない |
| [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm/blob/main/LICENSE) | MIT | iOS／iPadOSのrenderer(確定、2026-11-10、§20.6)。Gate 2は1.99.3で計測した。固定versionで依存し、上げるときはlicenseを再確認する |
| [tmux](https://github.com/tmux/tmux) | ISC | source組込みではなく外部CLIとして利用 |
| [SwiftNIO SSH](https://github.com/apple/swift-nio-ssh) | Apache-2.0 | iOS／iPadOSのSSH(確定、2026-11-11、§20.6) |
| [GRDB.swift](https://github.com/groue/GRDB.swift) | MIT | SQLite access候補 |
| [ripgrep](https://github.com/BurntSushi/ripgrep/blob/master/FAQ.md#how-is-ripgrep-licensed) | MIT または Unlicense | 外部CLI候補。プロジェクトではMIT条件を採用する案 |
| [highlight.js](https://github.com/highlightjs/highlight.js/blob/main/LICENSE) | BSD-3-Clause | macOSのSyntax highlightingで採用(確定、§21)。11.11.1を`App/Resources/highlight-js/`にLICENSEごと同梱する |
| [Tree-sitter core](https://github.com/tree-sitter/tree-sitter/blob/master/LICENSE) | MIT | 将来候補。各言語grammarは個別確認 |
| [Mosh](https://github.com/mobile-shell/mosh) | GPL-3.0系。iOS向け追加文書あり | アプリへ組み込まない。作業PCのClientは外部CLIとして呼ぶ(§20.5)。モバイルはSSHで進める(§20.6) |

### 23.3 branding

コードのlicenseと、名称・ロゴ・アイコンの利用可否は別問題として扱う。

- 独自プロダクト名を使う。
- 独自アイコンを作る。
- `Ghostty Mobile`等、公式派生に見える名称を避ける。
- Ghostty公式アイコンやブランド資産を流用しない。
- 必要な場合はAbout／Third-Party Noticesで「Terminal rendering powered by libghostty」等の正確なクレジットを行う。

プロダクト名はAgent Workflow Terminal(略称AWT)とする — 確定(2026-11-08)。GitHubのリポジトリ検索(`"agent workflow terminal"`)ではこのリポジトリ以外の2件は無関係で、Homebrewに同名は無かった(2026-11-08)。App Store、Google Play、商標、ドメインの衝突は未確認であり、配布の前に確かめる。

## 24. PoC優先項目

### Gate 1: macOS Terminal品質 — 最優先

**状態: 通過(2026-08-31)。** この結果を根拠に、macOS版rendererへのlibghostty採用を確定とした(§21.5)。

`SwiftUI + libghostty + PTY + tmux attach`で、実際のClaude Code／Codex／shellを動かす。

確認事項:

- VT互換性
- Metal描画とresize
- IME、日本語入力、絵文字、grapheme width
- copy／paste、selection、URL／path hit testing
- mouse protocol
- tmux split／zoom／attach／detach
- 大量output、長時間稼働、memory
- AppKit bridgeが必要な範囲

検証の証跡(実測値、スクリーンショット、再現手順)と、撤退基準への当てはめ、本体実装への申し送り15項目は`Spikes/gate1/README.md`の判定サマリにまとめてある。自動検証で残った項目(実IMEでのかな漢字変換、物理キーボード／マウス／トラックパッド、描画品質・体感遅延)は2026-08-31に手動で確認し、問題なしとした。

以下は本Gateでは検証しきれておらず、**本実装後に計測**する。

- 数時間〜数日規模の長時間稼働(スパイクでの実測は35分ソークまで)
- 複数surface(5〜10)同時のメモリ／CPUと`ghostty_surface_free`のリーク
- 外部ディスプレイ間の移動、scale factor変化、スリープ／復帰
- `vttest`相当の網羅的なVT検証

### Gate 2: ClientのTerminal

**作業PC(§20.5)**: libghosttyのsurfaceで`ssh -t … tmux attach`と`mosh … -- tmux attach`を起動し、実際のClaude Code／Codex／shellを動かす。

- Mosh経由で失われる端末機能(true color、クリップボード(OSC 52)、ハイパーリンク、マウス、bracketed paste)
- Wi-Fiの切り替え・スリープ復帰の後の再接続(SSHとMoshの比較)
- セッションを多数開いたときのSSH接続数と`ControlMaster`の効果
- Hostのセッションとの同時attach

**モバイル(§20.6)**: iPadの実機で`SSH → tmux attach → SwiftTerm`を確認し、iPhone、Androidへ広げる。

**iPadは計測済み(2026-11-10)。** 手順と結果は`Spikes/gate2-ipad/README.md`。日本語の変換中の文字が見えないこととOptionの組み合わせを除いて通り、この結果を根拠にSwiftTermを確定した(§20.6)。無料の署名の期限が切れた後の挙動と入れ直しの手間は、期限(2026-11-17)の後に測る。host keyの不一致の拒否と承認の削除、iPad multi-window、tmux 3.4での`smallest`の見え方は未計測である。iPhoneとAndroidは未実施。

確認事項:

- 日本語IME(ソフトウェアキーボードと外付けキーボード)
- VT互換性、絵文字のgrapheme width、selection、スクロール
- 外付けキーボードのEsc、Ctrl、矢印、⌘の組み合わせ
- host key verification
- 機器で生成した鍵による公開鍵認証(§20.6)と、Tailscale SSHを使えるか
- connection lossと再接続、app background／foregroundの後の自動再attach
- Wi-Fiとモバイル回線の切り替え(SSHで足りるか。§20.6)
- software keyboardと補助キーバー
- スマートフォンの狭い幅でAgent TUIが実用になるか
- iPad multi-window
- 同一tmux sessionへのHost＋モバイルの同時attachと`smallest`の見え方(§20.7。tmux 3.4と最新版の両方で)
- 無料のPersonal Teamの署名の期限と入れ直しの手間(§20.6)

### Gate 3: Agent Adapter

**実施済み(2026-09-03)。** 計画は`Spikes/gate3/PLAN.md`、実測記録と未計測項目は`Spikes/gate3/README.md`。この結果を根拠にAdapter API形状を確定した(§12.4)。**Gate 3の成立／不成立の判断そのものは行っていない** — 取得できない状態は`Unknown`として明示する方針が既に確定しているため(§12.3、下記「PoC後の判断」)、本Gateの産物は可否ではなくどこまで縮退するかの境界線である。

Claude CodeとCodexについて、共通状態をどこまで正確に取得できるか検証する。

確認事項:

- Working
- Question
- Permission
- Completed／Ready for Review
- Error
- Idle
- Unknown
- pane／processとの安定した紐付け
- version update耐性
- fallback時の誤判定

### Gate 4: hostctl

SSHで呼んだ`hostctl`(§21.4)から、Project一覧・セッション・Overviewの行・Diff snapshot・コメントを安全に取得・操作できるか検証する。

確認事項:

- JSON Lines framing
- reconnectとcursor
- protocol versioning
- large Diff／image transfer
- command injection防止
- path traversal防止
- project access boundary
- Hostのアプリが起動していないときの応答と、Clientの縮退(§20.3)
- Clientからのセッション作成で、session名と作成時のoptionがHostで作ったものと一致すること
- Clientからのコメント送信で、§9.2.2の判定がHostの送信の時点で行われること
- モバイルの断続的な接続での購読(stream)の再開

### Gate 5: snapshotと復元

- Diffを固定したまま背後のファイルが変更されるケース
- Refreshで新snapshotを作成し、旧コメントを保持できること
- worktree／tmux消失後の安全な復元fallback
- device別Drawer状態の復元
- worktree削除後のConsultation／Evidence参照

### PoC後の判断

Gate 1は通過済みであり、macOS版のTerminal renderer候補を再評価する必要はない(§21.5で確定)。Gate 2のiPadでは、SwiftTermは2つの手当て(日本語の入力欄とOptionの組み合わせ)を条件に成立とした(§20.6)。手当てが成り立たなければ、端末部品を次の候補(libghosttyをiOSでも使う案、`libghostty-vt`と自前の描画など)へ替えて測り直す。その間も外部の端末アプリからのSSH／Mosh接続は使える。Gate 3で取得できない状態は推測で埋めず、`Unknown`として明示する。

## 25. Terminal本体の未確定事項一覧

### Product／scope

- Mac専用から他PC hostへ広げるか
- v1、v2の正式な機能境界
- Clone RepositoryによるProject登録の経路(§16.1。既存Local Repositoryの経路を先に実装した)

### UI

- Project／セッション／Overviewの詳細レイアウト(左サイドバーだけ・既定表示・切り替えと操作の集約は§13で確定)
- Project Rootのセッションの行の見せ方(見出しを出さないので、そのセッションの名前をどうするか。現在の推奨: Agentの行だけを出し、Agentがいなければ「shell 1」「shell 2」と出す。§5.3)
- Drawerの初期幅、最大幅、split比率
- スマートフォン上のAgent TUI縮小戦略
- 同じディレクトリの2つ目以降のsession名の接尾辞の形(§3.5。現在の推奨は`-<n>`)
- Overviewの右クリックの割り当て(現在の推奨: Projectの見出しはProject Rootで新規セッション・Agentも起動する新規セッション・InactiveのActive化・登録解除、セッションの見出しは同じディレクトリで新規セッション・Agentも起動する新規セッション・閉じる・最後なら§3.4のClose。`+ New Task`はProjectの見出しの新規セッションに相当。paneのIDはpaneの行とセッションの見出しの右クリックに出す。§13)
- Projectの並べ替えの操作の形(現在の推奨: Projectタブの一覧の各行の上へ・下へのボタン。行のドラッグは使わない。並べ替えを設定画面のProjectタブだけで行うことは2026-11-13に確定。§13、Issue #1020)
- 固定する順の範囲(現在の推奨: Project Rootを先に、worktreeはActiveにした順、同じディレクトリは開いた順、paneはtmux上の順。§13)
- 表示中の印の細部とAgentのいないセッションの選べる行(現在の推奨: フォーカスのあるpaneに行が無いときとまだ観測できていないときは印を付けず、Agentのpaneが1つも無いセッションではその行に付け、行を押してpaneを選べたら次の観測を待たずに印を移す。印をフォーカスのあるpaneの行に付けることは2026-11-16に確定、Issue #1025。§13)
- worktreeのセッションの見出しとDiffの「対象」の表示名(現在の推奨: 作業ツリーのディレクトリ名、2つ目以降は既存の`名前 2`。§5.3)
- 全セッションの作業概要の右クリック一覧を廃止し、Overviewへ一本化する(現在の推奨。§5.3)
- Overviewのサイドバーの開閉状態と幅を再起動後に引き継ぐか(現在の推奨。§13)
- Diffコメントの送信先(メインpane、§9.2)の候補に、同じworktreeの他のセッションのpaneを含めるか
- Project移動とセッション移動のショートカットが両端で循環するか(§5.4。現在の推奨は⌃Tab／⌃⇧Tabと同じく循環させる)
- ウィンドウの細部(現在の推奨: 項目の名前、ウィンドウの名前、ショートカットと⌘Spaceと通知の対象、サイドバーの状態、警告の出し方、到達できるProjectの無いウィンドウの扱い。Projectの切り出しと結合、Overviewの範囲、閉じたときの戻し先、復元は2026-12-08に確定。⌘Spaceで隠して出したときに隠す前の状態にすべて戻ることは2026-12-16に確定、Issue #1041。§5.5、Issue #1032)
- ⌃Tab／⌃⇧Tabと⌘↑／⌘↓の移動順(現在の推奨: 最後に使ったウィンドウの中でProjectをまたいで、§13のProjectの順と固定の順で次／前のセッションへ移動。Projectの順そのものは2026-11-13に確定。§5.4)
- Viewer DrawerとCloseの確認の対象範囲の細部(現在の推奨: Drawerの状態は同じディレクトリの複数のセッションで共有し、⌘⇧C／⌘⇧Dとメニューは表示中のセッションのディレクトリのDrawerだけを開閉し、並びと幅は全体で共通にする。Closeとセッションを閉じる確認は、別のセッションを表示している間は隠すだけで破棄せず、戻れば同じ段階で出す。対象のworktreeのセッションがもう無いとき(途中で止まったCloseの結果など)は、表示中のセッションによらず出す。Overviewで表示中でないセッションを閉じるときは、そのセッションへ表示を切り替えてから確認を出す。開いたセッションのディレクトリだけを対象にすることは2026-11-20に確定、Issue #1027。§3.4、§6.1、§13)

### Agent

- 各Adapterが採用するsignalの組み合わせ(個々の信号の採用基準は§12.5で確定。どう合成して7状態へ落とすかは実装時に決める)

### Git／Diff

- rename、binary Diff、submodule、LFS
- 競合(unmerged)ファイルの差分本文(combined diff)の表示方法
- detached HEADのworktreeでCloseの3(worktree削除)を条件付きで許すか(例: HEADがどれかのrefから辿れ、未commit変更と作業途中の状態が無いとき。2026-11-13に保留。§3.4)

### 通知

- Macのローカル通知の起動直後の基準とまとめ通知・前面時の判断待ちの抑止・要対応(種別不明)の通知・bundle外での無効化(§11.2で現在の推奨。重複・再接続・消失した対象の扱いは§11.2で確定)

### リモート(Client)

- `hostctl`のprotocol、versioning、権限、再接続(§21.4)
- Clientで提供する機能の範囲と時期 — 作業PCのCode ViewerとFile Browser、Evidence、Ask Agent、`.html`／`.md`をOSの既定アプリで開く(作業PC。§7.3)、§3.1の通常のセッションを閉じる操作、Close、Active／Inactiveの切り替え、Projectの登録と解除(§20.3、§20.4)
- 1つのmacOSアプリのプロセスがHostとClientを兼ねるか(作業PCが自分のProjectのHostにもなるか)(§20.5)
- モバイルへのPush通知の経路(§11.2。2026-11-08にCloudKitの確定を取り消した)
- Tailscale SSHを鍵の代わりに使えるか(§20.6)
- Androidの対応OSの下限と配布経路(§20.6)

### Storage

- DB schemaとmigration
- encryption at restの要否
- soft limitの初期値と適用単位
- cleanup候補の選び方
- backup／export／import

### OSS

- Contributor License Agreement／DCOの要否
- license scan tool
- SBOM形式
- Ghostty attribution文言
- Macアプリの配布経路(Developer ID等)。iOSはv1でApp Storeを使わないことを§20.6で確定

---

# Part II. Agent Skillsの内部設計

> この部はTerminalアプリの仕様ではなく、アプリとは独立してAgentの中で動くAgent Skills(要件定義から独立レビューまでのphase構成)の設計案であり、製品名のWorkflow(§0)が指すものでもなく、このリポジトリ自体の開発ルール(`CLAUDE.md`)でもない。TerminalはAgentを制御せず、ここに書かれた内容に依存しない — 両者の接点はpaneユーザー変数による連携(§12.7)と§32の原則だけである。

## 26. Terminal本体との責務分離

Agent Skillsの内部設計は、Terminalアプリ本体の仕様とは別に管理する。

| 領域 | Agent Skills | Terminal本体 |
|---|---|---|
| Project規則に従うworktree作成 | 担当 | 検出・表示・Active管理 |
| 要件対話 | 担当 | Terminal／質問UIを提供 |
| 詳細設計 | 担当 | 状態と成果物を表示 |
| 実装、test、commit | 担当 | Agent TerminalとGit閲覧を提供 |
| 検証、PR作成 | 担当 | Ready for Review／Diff／Evidenceを表示 |
| Evidence撮影 | 担当 | 取り込み・閲覧・注釈・保存 |
| 不足要件の質問生成 | 担当 | Agent-native UIを優先し、必要ならfallback表示 |
| phase orchestration | Agent Skills側 | 実装サイクル自体は管理しない |
| Agent状態の通知 | 任意のsignal提供 | Adapterで正規化して通知 |

Terminalは、Agent Skillsが存在しなくても通常Terminalおよびworktree managerとして動作できることを目標とする。

## 27. Agent Skillsで確認できた意図

次はユーザーから提示された方針であり、Agent Skills側の設計入力として扱う。

- 開発を要件定義、詳細設計、実装のphaseに分ける。
- 要件定義は人とAIの対話で進め、人がレビューする。
- 要件レビュー後は、可能な限りPR作成までノンストップで進める。
- phaseごとにAgent contextをclearする。
- phase間の引き継ぎはchat historyではなくfileで行う。
- worktreeの命名、配置、作成はProject rulesに従ってAgentが担当する。
- Agentが生成したEvidenceをPR作成時に利用できるようにする。

ただし、次章以降の詳細なphase構成、artifact名、state machineは参照会話で提案された設計案であり、ユーザーによる最終確定はしていない。

## 28. 現在のAgent Skills設計

### 28.1 phase構成 — 確定

```text
Requirement Session
  Human × AI
  ↓ requirements artifact
  Human approval
        ↓
Design Session (fresh context)
  ↓ design + task plan artifacts
  automatic design gate
        ↓
Implementation Session (fresh context)
  ↓ code + tests + commits
        ↓
Review Session (fresh context)
  ↓ requirement/design/diff verification
  ├─ NG → new Implementation Session
  └─ OK → PR creation
```

当初の3phaseに、実装とは別contextのReview／Verify sessionを追加した**4phase構成を最終目標として確定**とする。各phaseの入力・出力・終了条件などの詳細は未確定である(§31)。

### 28.2 context isolation案

- Requirement、Design、Implementation、Reviewはそれぞれfresh sessionを使う。
- 却下案や試行錯誤を次phaseのcontextへ暗黙継承しない。
- 引き継ぐ情報は明示したartifact fileに限定する。
- Review NG後も以前のImplementation sessionをresumeせず、新しいsessionへreview artifactを渡す案とする。

### 28.3 Human interrupt案

「ノンストップ」と「Agentが不足要件を勝手に決める」を分離する。

- 設計裁量内の判断はAgentが続行する。
- product behaviorや受け入れ条件を変える要件不足はHumanへ質問する。
- Human回答が必要なときだけ処理を中断する。

何を設計判断とし、何を要件判断とするかの境界は未確定である。

## 29. Artifact案 — 未確定

会話では次の固定artifact案が提示された。

```text
.ai/
├─ requirements.md
├─ design.md
├─ task-plan.md
├─ status.json
└─ review.md
```

### requirements.md案

- Goal
- Requirements
- Acceptance Criteria
- Out of Scope
- 人が承認した結果

### design.md案

- Architecture
- Changes
- Decisions
- Risks

### task-plan.md案

- Implementation Agentが順に実行する作業項目
- designを再解釈するのではなく、設計をcodeへ変換するための計画

### review.md案

- Requirement coverage
- Design compliance
- Bug
- Security
- Test coverage
- Unnecessary changes
- 修正要求または承認

### status.json案

- 現在phase
- status
- block reason
- artifact versions
- next action

これらのfile名、schema、配置、Gitへcommitするか、更新責任、承認表現はすべて未確定である。

## 30. Agent state machine案 — 未確定

```text
DRAFT
  ↓
REQUIREMENT
  ↓
REQUIREMENT_REVIEW
  ├─ Reject → REQUIREMENT
  └─ Approve
       ↓
DESIGN
  ├─ requirement ambiguity → HUMAN_REQUIRED
  └─ design complete
       ↓
IMPLEMENT
  ├─ retryable failure → IMPLEMENT
  └─ implementation complete
       ↓
VERIFY
  ├─ reject → new IMPLEMENT session
  └─ approve
       ↓
PR_CREATING
  ↓
PR_READY
```

このstate machineはAgent Skills側の内部状態であり、Terminal共通Agent Stateと同一にしない。

対応関係の例:

| Agent Skills内部状態 | Terminal共通表示の候補 |
|---|---|
| REQUIREMENT／DESIGN／IMPLEMENT／VERIFY | Working |
| HUMAN_REQUIRED | Needs Attention / Question |
| retry不能error | Needs Attention / Error |
| PR_READY | Ready for Review |
| 判定不能 | Unknown |

このmappingもAgent Adapter実験後に確定する。

## 31. Agent Skills側の未確定事項

- 要件定義後のHuman reviewだけで十分とする条件
- 自動Design Gateの検査内容
- 不足要件と設計裁量の判定基準
- 各phaseの入力、出力、終了条件
- artifact file名とschema
- artifactをGit管理するか
- review NG時の最大loop回数
- retry不能時の停止条件
- Implementation Agentが設計不備を発見した場合の戻り先
- Review Agentの独立性と利用model
- PR作成条件
- Evidence撮影の必須条件
- Agent-native質問UIとfile-based質問の使い分け
- ハーネスがTerminalへ概要・タスク完了を伝える条件(いつ・どの粒度で書くか)。伝える形式はtmuxのpaneユーザー変数として§12.7で確定済み
- Claude CodeとCodexで共通Skillを使う方法

## 32. TerminalとAgent Skillsの統合原則

今後の設計では、次の原則を維持する。

1. Agent SkillsがTerminal専用APIなしでも実行できる。
2. TerminalはAgent Skills固有fileの存在を必須にしない。
3. より正確な状態が取得できる場合だけAdapterで拡張する。
4. 質問はAgent-native UIを優先し、file／API方式はfallbackまたは拡張とする。
5. worktree作成規則、設計判断、実装loopはAgent Skills側に置く。
6. TerminalはProject、worktree、tmux、状態、通知、閲覧、review snapshot、履歴、Evidenceを担当する。
7. Agent Skills内部状態が取れない場合、Terminalが推測でphaseを作らない。
8. Agent Skillsの実装サイクルとTerminalのDiff Review履歴を強制的に1:1対応させない。

---

# 付録A. 確定事項チェックリスト

- [x] 全Project／Task／Agent paneの短い概要と状態アイコンをOverview(各ウィンドウの左サイドバーだけ、既定で表示。ウィンドウを分けたときはそのウィンドウのProjectだけ。§5.5)に表示。独立した表示と形態の選択は廃止(2026-11-08、§13)
- [x] 概要は任意のハーネス連携と手入力に対応し、観測できない現在地を推測しない
- [x] paneの応答終了とハーネスによるタスク完了を区別し、完了通知は後者を根拠にする
- [x] P2を維持する(モバイルの導入順序は2026-11-08に撤回し、§20.8の順序へ置き換えた)

- [x] 1 Task = 1 worktree。1つのworktreeとProject Rootに1つ以上のセッションを開け、セッションごとに独立したtmux sessionを持つ
- [x] Project Rootは別枠の常設tmux session(セッションは最低1つ残す)
- [x] worktreeの安定IDは管理ディレクトリの絶対パス、tmux session名は安定IDだけから導出する`awt-<slug>-<安定IDのSHA-256先頭8桁>`
- [x] アプリはユーザーの既定tmuxサーバを使い、専用socketへ隔離しない
- [x] 開発中のUI確認の起動だけは`AWT_TMUX_SOCKET_NAME`の専用socketを使い、不正な値では既定サーバへ倒さない(2026-11-02)
- [x] 新規セッションは選択して端末にフォーカスを渡す。bare repositoryのProjectではProject Rootでの新規作成を無効にする(§3.1)
- [x] 新規セッションの項目を、シェルだけを立ち上げる通常の項目と、Projectの起動コマンドでAgentも起動する項目の2つにする(2026-11-10、§3.1、Issue #805)
- [x] Projectごとに名前を伏せて表示できる。設定は設定画面(⌘,)のProjectタブのチェックだけで行い、メニューもショートカットも置かない(2026-11-12にメニューから改めた、Issue #1016)。伏せた名前は1文字目と伏字にする。伏せるのはアプリのUIだけで、設定画面の一覧、worktree名、tmuxのsession名、端末の中は対象にしない(2026-11-12、§13、Issue #1001)
- [x] タブ列をなくし、セッションの切り替えと見出しの右クリック操作をOverviewに集約する。Projectの追加もOverview内に置く。質問回答・Agent停止・PR操作は移さない(2026-11-08、§5.3、§13)
- [x] Agentが公開したbranch名の表示と、Agentが作業中のworktreeへの追従は行わない。Overviewにbranch名を出さず、Code／Diff／EvidenceとDiffコメントはセッションのディレクトリを対象とする(2026-11-09、§5.3)
- [x] OverviewにProject Rootという見出しを出さない(2026-11-08、§5.3)
- [x] branch名による名前・省略・`_1`／`_2`と見出しへのbranch副表示を取り下げる(2026-11-08、§5.3)
- [x] 同じディレクトリの2つ目以降のsession名は、安定IDからの導出結果に接尾辞を足して区別する(形は未確定)
- [x] セッションは最初からのものと後から足したものを区別しない。最後の1つ以外を閉じるとsessionも終了し(shell以外のプロセスが動いていれば確認)、worktreeの最後の1つを閉じるときだけCloseの4択を出す
- [x] モバイルの`+ New Task`もProject Rootのディレクトリで新しいsessionを作ってattachする。モバイルはworktreeを作らずAgentも起動しない
- [x] アプリの再起動後は、tmuxに残っている2つ目以降のsessionを命名規則から見つけ直してセッションを復元する(2026-11-01)
- [x] 同じディレクトリに他のセッションが残っているセッションが外部から終了したら、そのセッションを自動で閉じる。最後の1つとdetachは再接続の操作を出して残す(2026-11-01)
- [x] 1つのworktreeに複数のセッションがあるとき、各セッションの代表状態はそのセッションのpaneだけから求め、Overviewもsessionごとに分けて並べる(2026-11-01)
- [x] 新規出現したworktreeは自動でActiveにせず、Inactiveから始める。Active化は人がOverviewで選ぶ(2026-11-08で改定。以前は観測中の新規出現を自動Active化していた)
- [x] Project RootのAgentは実装の指示を受けたらworktreeを作り、`hostctl worktree open`で作らせたセッションへ作業を渡して自分は終える。手順はClaude CodeのSkill Pluginで知らせる(2026-11-08、§3.1、§21.4)
- [x] `hostctl worktree open`はInactiveのworktreeもActiveにする。Host上のAgent専用で、Clientの操作には含めない。作ったセッションへ表示を切り替えない(2026-11-08、§3.1、§3.2)
- [x] Agentの起動コマンドはProjectごとにアプリで設定して`hostctl`の応答で返す。`hostctl worktree open`のセッションではアプリはAgentを起動しない(2026-11-08、§3.1。人の操作の扱いは2026-11-10に改定)
- [x] `+ New Task`で開いたセッションは、Agentがworktreeを作ってディレクトリを移してもsessionは移動せず、Project Rootのセッションのまま残す(2026-11-08)
- [x] Active/Inactiveは再起動を跨いで復元する。停止中に現れたworktreeはInactiveから始め、停止中に消えたworktreeは起動直後の1回目のスキャンでは落とさず到達不能として保持する
- [x] 起動後のスキャンでもgitの一覧に無いworktreeと、作業ツリーが存在せずgitが`prunable`とするworktreeは、消失として落としActive指定も消える。lock済み・入れないだけの到達不能は保持する(2026-11-02)
- [x] §19.2の候補の表示は専用の画面を作らず、同じProjectのMain(Project Root)のセッションを選ぶことで満たす(2026-11-02)
- [x] GRDB正式採用までの再起動を跨ぐ状態はApplication Support配下のJSONへ暫定保存する(schema／migrationの決定とはしない)
- [x] 作業ツリーへ到達できないworktreeは`到達不能`として保持し、Activeならセッションに残してグレーアウトし選択不可、InactiveならInactive一覧に選択不可で並べる。検出結果は消失と未観測を区別してActive/Inactiveを保つ
- [x] bare repositoryをProject Rootに持つレイアウトではProject Rootを持たない(`projectRoot == nil`を正常系として扱う)
- [x] Closeは4択(UIのみ／tmux session終了／worktree削除／マージ済みbranch削除)、削除系は未commit・未push・未mergeを検査して警告する
- [x] 未merge検査が使うProjectの既定branchは`origin/HEAD`、無ければmain worktreeのbranch。壊れた値ではフォールバックせず、特定できなければ判定不能として警告する
- [x] Close削除系の検査にignoredファイルの存在を含める。upstream設定はあるが追跡refが無い状態は未push／push済みと別の状態として扱う
- [x] 「マージ済み」の判定はancestor判定に加え、patch相当の同一性(squash merge)も検出する
- [x] HEADがbranchを指していない(detached HEAD)worktreeでは、Closeの3(worktree削除)と4(branch削除)を拒否し(既存の警告して続行可な検査より強い扱い)、1と2だけを選べる。実行直前の読み直しでも、1と2はdetachedと別のbranchでは中止せず、作業途中だけで中止する(2026-11-13、2026-09-08の「Closeそのものを拒否する」を置き換え、§3.4)
- [x] detached HEADで3と4を拒否するとき、作業途中の状態が無ければ`git switch -c <名前>`でbranchを作る案内とHEADを含むremote branchを示し、rebase／mergeの完了の案内は作業途中の状態があるときだけ出す(2026-11-13、§3.4)
- [x] Closeの拒否対象はmerge／cherry-pick／revert／rebase／bisect／`git am`の途中状態と未完了のsequencerを含む「作業途中」全般。観測できなければ拒否する
- [x] Closeの拒否条件は計画時と実行直前(session終了の前)の2回判定し、実行直前にHEADが変わっていれば何も実行しない。branch削除を含む計画では、マージ判定に使ったbranch先端との一致も確かめる
- [x] lockされたworktreeとsubmoduleを含むworktreeでは、Closeの3(worktree削除)と4(branch削除)を拒否し、1と2だけを選べる。lockは`-f -f`で外さず理由を表示してshellでのunlockを案内し、submoduleを含むものはshellでの削除を案内する。実行直前にも読み直す
- [x] 選択肢4のbranch削除は`git branch -D`で、アプリが「マージ済み」と判定したbranchに限る。squash mergeと判定したときは確認で強制削除を明示する
- [x] Overviewのマージ済みの印の判定は、一度マージ済みと判定したbranch先端の答えを既定branchが進んでも使い回し(鍵はbranch先端とProject)、GitHubにアクセスせずローカルのrefだけを読む(§3.4、2026-11-11、Issue #879)
- [x] worktree内はpane分割中心、tmux window追加を基本にしない
- [x] Agent Terminal中心
- [x] Viewer Drawerは常に1ペインで、別の内容を開くと置き換える(2026-10-31、最大2分割を廃止)
- [x] Code／Diff／Evidenceを必要時だけ表示
- [x] MacのViewer Drawerは端末の右に並べて表示するだけとし、Overlay／Fullscreen表示は設けない
- [x] Drawerの中身(Code／Diff)の並びはそれぞれ「左右」か「上下」から選び、開閉・切り替え・再起動をまたいで保つ。既定はCodeが左右、Diffが上下。幅による自動の切り替えはしない。「上下」は区切りをドラッグできる
- [x] 選んだ並びが収まる幅をDrawerの最小幅にする(「上下」は240pt)
- [x] File Browserはignoredを含む全ファイル、lazy load
- [x] trackedファイルのGit状態はindex／worktreeの2軸を保持し、ディレクトリへ配下の状態を集約しない
- [x] 大容量ファイルのデフォルト閾値は1 MiB／50,000行、バイナリは先頭8 KiBのNULバイトで判定
- [x] `Open anyway`後も絶対上限（デフォルト16 MiB）までで打ち切り、打ち切りを表示する。バイナリは確認後も本文を出さない
- [x] worktree root直下の`.git`は列挙しない。サブモジュール配下はGit状態なし
- [x] Code Viewerはread-only、自動更新、history／blameあり
- [x] DiffはCommit／Base／Branchの3種
- [x] Code／Diff／EvidenceはViewer Drawerで開き、別窓は設けない。Diffの比較元の指定はDrawer内で行う
- [x] 検索結果を選んでAgentへまとめて渡す機能は提供しない(2026-11-12、§8.1。当初の確定を撤回)
- [x] Code ViewerとDiffの`.html`／`.md`は、作業ツリーの今のファイルをOSの既定アプリで開ける(Mac専用。作業PCのClientでの扱いは2026-11-08から未確定)。アプリ内レンダリングはしない(2026-11-01)
- [x] submodule内のuntrackedファイルはDiffで観測しない(`--ignore-submodules=untracked`を明示)
- [x] Diffはsnapshot、Refreshで新snapshot
- [x] Diffを開いたらボタン操作を待たずにsnapshotを作って表示し、種類や比較先を選び直したときも作り直す(2026-11-11、§9.3)
- [x] Diff snapshotにReview状態(`Reviewing`／`Reviewed`)を持たせず、過去のsnapshotを選ぶ履歴メニューも置かない(2026-11-11、§9.3)
- [x] Base branchはユーザーが選び直した値→分岐元(branchのreflogの最古の`branch: Created from <ref>`)→`origin/HEAD`の既定branch→ユーザー選択の順で決め、結果をセッションごとに記憶する。`@{upstream}`は使わない(2026-11-11)
- [x] Diffの分岐元は、今のbranchと同名のremote-tracking ref(すべてのremote)を採らない。作成後の`branch: Reset to <ref>`を作成時の記録より優先する。`rebase --onto`と、同名の別の名前空間のrefを採りうる場合は限界として残す(2026-11-11、§9.1.1、Issue #838・#841・#900)
- [x] SessionStart hookは、アプリに登録されたProjectかを`hostctl`の読み取り専用の問い合わせで確かめてから知らせる(2026-11-11、§3.1、Issue #819)
- [x] Base／Branch Diffのrangeはmerge-base起点 (base branchの進行分をレビュー範囲へ混ぜない)
- [x] Base／Branch Diffはworking tree・staged・untrackedを含め、出所を5種(競合(unmerged)を含む)で区別表示する (ignoredは含めない)。競合(unmerged)は一覧とDiffに表示するがコメント送信の対象外
- [x] Diffコメントは単体／batchでAgentへ送信
- [x] Diffレビューコメントの送信は`Idle`と`Completed`のときだけ許可し、他状態(`Working`／`Question`／`Permission`／`Error`／`Unknown`)と状態エントリが無いpaneでは送信操作を無効化してコメントをUI側に保持する
- [x] GitHub PR review連携はしない
- [x] Consultationはfresh contextが基本、paneは再利用
- [x] Consultation LogはProject単位で永続化し、Gitには載せない
- [x] Agent-native質問UIを優先
- [x] fallbackの質問はpaneユーザー変数から読み、回答はテキスト注入で送る。worktree内のファイルは読まない
- [x] 全worktree横断Questions Inboxは作らない
- [x] Mac／mobile通知とdeep link
- [x] 判断待ち通知は状態へ入った遷移1回につき1回、再接続時は未配達・未対応分を1件にまとめてOverviewへ、消失した対象は1つ上の階層を開いて理由を表示
- [x] 長時間`Unknown`の通知は既定OFF、ON時の既定は10分
- [x] Agent Adapterで複数Agentを抽象化
- [x] Unknownを正式状態として扱う
- [x] Adapterの状態取得はevent購読が基本形、pollingはAdapter内部の実装詳細
- [x] 生存確認と状態観測はAPIとして分ける(`Agentが居ない`は`Unknown`ではない)
- [x] 画面の変化の履歴はAgentのプロセスごとに持つ。paneが移っても同じプロセスなら引き継ぎ、プロセスが変われば最初の採取を`Unknown`とする
- [x] 状態観測は種別不明でも大分類だけを伝えられる(AgentStateの7状態語彙は変えない)
- [x] `Unknown`の理由は列挙型で持ち、表示専用の文字列と分ける
- [x] HostはメインPC(Mac Studio)のこのアプリ、Clientは作業PC(MacBook Pro)とiPhone・iPad・Android。ClientはTailscale上でHostへ接続して操作する(2026-11-08)。モバイルの接続はSSH(2026-11-10)
- [x] ClientはtmuxのsessionだけでなくProjectとセッションまで再現し、セッション一覧の表示・開いているセッションのDiffの確認・Diffへのコメントができる(2026-11-08)
- [x] 同一tmux sessionへ複数deviceからattach、入力排他なし
- [x] 複数device同時attach時の`window-size`は`smallest`、自分の作ったwindowごとに設定(`-g`は使わない)
- [x] tmuxのサポート下限は3.4、3.5未満はZWJ表示の警告のみで機能制限なし
- [x] tmuxが見つからなければ探した場所と導入手順を案内し、設定で実行ファイルのパスを上書きできる。アプリからインストールしない
- [x] tmuxのパスの上書きは設定画面の入力欄(UserDefaults)で与え、次の起動から反映する。使えない上書きでは既定の探索場所へ落ちない(2026-11-03)
- [x] Resume時はTerminalが適用するはずのoptionが未設定のときだけ適用し直し、ユーザーが設定した値は上書きしない
- [x] 例外として`detach-on-destroy on`はResumeのたびに無条件に入れ直す(sessionが消えたときの誤入力を防ぐ。2026-11-03)
- [x] Resume時の`window-size`の修復はcurrent windowだけを見て、未設定(`show-options -w`の出力が空)なら入れる(2026-11-03)
- [x] session用意に失敗したセッションは`再試行`操作を出し、自動では再試行しない
- [x] attachが終わったセッションは明示操作で再接続し、sessionが消えていれば保証付きで作り直す。自動再attachはしない
- [x] attachが終わったセッションは自動では閉じず、消えるのは人がCloseしたときだけ
- [x] 起動時の復元でsessionが消えていたセッションは、選んでもsessionを黙って作らず、表示中と同じ再接続の操作を出す(2026-11-02)
- [x] Overviewで選んだActive化は、確認なしにsessionを作る(2026-11-02。自動でActiveになった新しいworktreeの項は2026-11-08の自動Active化の廃止で無くなった)
- [x] CloseしたworktreeもOverviewからActiveへ戻す。見出しへの割り当ては現在の推奨(§13)
- [x] gitのサポート下限は2.39、下限未満は警告のみで拒否しない
- [x] paneへのテキスト注入は`load-buffer` + `paste-buffer -p`、受け側次第で実行され得ることは残存リスクとして受容
- [x] `scrollback-limit` 10MBと`history-limit` 10000を製品既定として明示(tmux側はsession単位)
- [x] アプリ側の製品既定はコードからlibghosttyへ与え、このアプリ用の設定ファイルで上書きできる(2026-11-03)
- [x] 代表状態はNeeds Attention／Ready for Reviewへ即時反映、`Idle`／`Unknown`へ入る遷移は遷移元を問わず9秒保持
- [x] Adapterが使う信号はGate 3の混同行列に数字が残るものに限る。ただしGate 3の記録に写っていない画面の信号は、実機の画面のfixtureと`replay-swift --score`で後退が無いことを確かめて採用してよい(2026-11-09、§12.5)
- [x] Claude Code／Codexの初回起動時trust promptはPermission信号に含め、セッション優先度で`Needs Attention`として扱う(信号採用時のfixture化・再採点は§12.5に従う)
- [x] tmuxコマンドの組み立てと実行を分離し、ローカル実行の型はhost platformに限定
- [x] mobileは同じTerminal TUI + 汎用補助キーバー
- [x] macOS版の`TerminalRenderer`にlibghostty(完全版)を採用(PoC Gate 1通過、2026-08-31)
- [x] libghosttyは`App/ghostty-ref`のtag(現在`v1.3.1`)へ固定し、事前ビルドしたxcframeworkをRelease assetとsha256照合で配布する。upstreamへ自動追随しない
- [x] 対応OSの初期versionはmacOS 14以上、iOS／iPadOS 17以上
- [x] Application Support上の保存先は`AgentWorkflowTerminal/`、Project別データは`projects/<project-id>/`配下(DB・ファイル構成は未確定)
- [x] libghostty(完全版)の採用対象はmacOS版のみ、モバイルrendererはmacOSと共通であることを要求せず実現可能なものを採用(Androidを含むモバイル全体に当てはめる)
- [x] surfaceのプロセス終了後に作り直すかは上位レイヤが決める(rendererは状態と`restart`を公開するだけ、生成失敗のリトライはrenderer内部の責務)
- [x] Project登録はlocal選択またはclone
- [x] 登録済みProjectの一覧はApplication Supportに保存して再起動を跨いで復元する
- [x] 登録解除は確認のうえ「登録だけ解除」か「tmux sessionとアプリ内データも削除して解除」を選ぶ。repositoryとworktreeには触れない
- [x] 保存データを読めなかったProjectは、「削除して解除」でもアプリ内データを残す(2026-11-03)
- [x] Git認証は既存環境へ完全委譲
- [x] Git GUIは閲覧中心
- [x] UI状態はdeviceごとに独立復元
- [x] Evidenceはscreenshot + metadata、pin／rectangle annotation
- [x] Evidence取り込みはfile watch + API
- [x] EvidenceはTerminal管理領域へ保存し、worktree削除後も保持
- [x] Storage画面を一本化
- [x] 容量上限は設定可能なsoft limit、自動削除なし
- [x] URLはlocalhostを含め外部browser
- [x] Web Preview／DevTools／VNCは作らない
- [x] 単一ユーザー前提(マルチユーザー／チーム共有は対象外)
- [x] 本体licenseはMIT
- [x] 正式プロダクト名はAgent Workflow Terminal(略称AWT)。名前のWorkflowはPart Iの人とAgentの作業の流れを指し、Part IIのAgent Skillsを指さない(2026-11-08)
- [x] リモート到達性は既存VPNへ委譲、独自リレー／NAT越えは持たない
- [x] 構造化データ提供はHostのアプリ(Host Core)の起動中のみ、独立daemonは作らない
- [x] Push通知はopt-inの軽量中継 + 最小payload(コード・出力は載せない)
- [x] v1のiOSアプリはXcodeからDevelopment署名で実機へ直接入れ、TestFlight／App Store配布とApp Store審査はv1対象外
- [x] iOSアプリの接続鍵は端末ごとに生成してKeychain(ThisDeviceOnly)に保持し、端末の外へ出さない。公開鍵の表示のみで、鍵の管理機能は作らない
- [x] 鍵と`known_hosts`は機器間で同期しない(接続先のCloudKitでの同期は2026-11-08に撤回)
- [x] 文書化・検証するVPNの例はTailscaleだけとする
- [x] UI名称は`Ask Agent`(Agent非依存)
- [x] Diffコメントの送信先は実装Agent pane
- [x] コメントanchorは出所を含む6要素(snapshot ID／出所／パス／側／行範囲／テキストハッシュ)、新snapshotへの推測追従はしない
- [x] メインpane(= 実装Agent pane)はworktreeごとにユーザーが明示選択して登録し、自動決定しない
- [x] ハーネス連携はtmuxのpaneユーザー変数で受け取る(`@awt_status`/`@awt_done`は`<agent-pid> <値>`でハーネスが、`@awt_purpose`はアプリが書く。`@awt_purpose`の値は手入力と、引き渡しで受け取ったIssueの概要(2026-11-11、#837)。`@awt_done`は2026-11-08のターンの識別の決定で`<agent-pid> turn=<エポックミリ秒> <token>`。§12.7)
- [x] 概要の「目的」は手入力優先(引き渡しで書いた値も手入力と同じに扱う。2026-11-11、#837)、「現在地」は連携値のみ(無ければ空欄)
- [x] worktreeへ引き渡すときにIssueの概要(タイトル)を渡し、アプリが新しく作ったセッションのpaneの`@awt_purpose`に書く。`--prompt`に含めてClaude Codeのtitleに任せる案は採らない(2026-11-11、§3.1、§12.7、#837)
- [x] 連携由来の現在地とタスク完了はAgentプロセス単位の寿命で、完了表示は同じpaneが再び`Working`になったら(応答終了から`Working`へ入ったら)解除する
- [x] `Ask Agent`で使うAgent CLIは起動のたびに選ぶ
- [x] 概要の「目的」の手入力はOverviewの行で直接編集し、入力箇所はそこ1つに限る
- [x] 目的が未入力のpaneは、tmuxの`pane_title`を目的欄の既定の表示(placeholder)にし、`@awt_purpose`へは書かない。(2026-11-03)。titleの先頭の記号(So)とその直後の空白は剥がす(2026-11-04、#604。前日の「接頭辞は剥がさない」を変更)。titleが状態表示になるCodexのpaneでも今のまま出し、Adapterで見分けて隠さない(2026-11-04、#589)
- [x] OverviewのProjectの見出しは開閉でき(既定は開)、閉じたProjectのNeeds Attentionは見出しに件数で示し代表状態の記号は出さない。開閉の状態は再起動後も引き継ぐ(2026-11-03、形態の共有は2026-11-08に廃止)
- [x] Projectを単位に別のウィンドウへ切り出し、既存のウィンドウへ結合できる。操作はOverviewのProjectの見出しの右クリックに置く。Projectは常にちょうど1つのウィンドウに属し、各ウィンドウの仕様は同じとする。Hostのローカルの動作だけを対象とする(2026-12-08、§5.5、Issue #1032。「メインwindowは1枚」を改めた)
- [x] ウィンドウを閉じたら、中のProjectは残りのウィンドウのうち最後に使ったものへ戻す。最後の1枚を閉じるとアプリが終了する(2026-12-08、§5.5)
- [x] ウィンドウの分け方と位置を再起動後も復元する(2026-12-08、§5.5、§16.1)
- [x] 各ウィンドウは、選択中の1 Projectのセッションを表示する。切り替えはOverviewで行い、ツールバーのProjectメニューは置かない。到達できないProjectの登録解除は設定画面で行う(2026-11-09)
- [x] 通知は登録済みの全Projectを、Overviewはそのウィンドウの全Projectを対象にする(選択中のProjectに限らない。Overviewの範囲は2026-12-08に改めた、§5.5、§13)
- [x] 状態表示はSF Symbolsの固定セットで状態ごとに形を変え、色は補助、accessibility labelは状態名。`Unknown`に専用の形
- [x] 状態と記号・色の対応表(§5.3)。要対応(種別不明)に専用の形、`Completed`の表示名は「応答終了」
- [x] OverviewはProjectをユーザーが並べ替えた順(2026-11-13に登録順から改めた)、Project内は開いた順に固定し、Needs Attentionは印と件数で示す。⌘⇧Oは左サイドバーの開閉だけを切り替える(2026-11-08、§13)
- [x] Projectの並べ替えは設定画面(⌘,)のProjectタブだけで行い、Overviewには並べ替えの操作を置かない。Projectタブの一覧は「Project」1つにまとめ、各行に名前を伏せるチェックを置き、到達できないProjectも含めて並べ替える。この順をOverview・⌃Tab／⌃⇧Tabと⌘↑／⌘↓の移動・Projectタブに使い、§16.1の保存先に保つ。新しく登録したProjectは末尾に入り、ClientはHostの順に従う(2026-11-13、§5.4、§13、§16.1、§20.3)
- [x] ⌘修飾のショートカットはアプリが使い、tmuxのprefixと端末への打鍵には割り当てない
- [x] 例外としてセッションの切り替えの⌃Tab／⌃⇧Tabはアプリが使う(2026-11-03)
- [x] 既定のショートカットはProject移動⌘⌥↑／⌘⌥↓、セッション移動⌘↑／⌘↓、Overview・Code・Diff・Evidenceの開閉⌘⇧O・⌘⇧C・⌘⇧D・⌘⇧E。ショートカットで移動したときも画面上の選択(Overview・スクロール・フォーカス)を移動先に合わせる(2026-11-08、セッション移動のキーは2026-11-09に変更)
- [x] 表示中のセッションのProjectをOverviewで閉じる／開くショートカットの既定は⌘←／⌘→。端末と入力欄の行頭・行末への移動と重なることを受け入れる。閉じてもセッション移動の順は変えない(2026-11-12、§5.4、§13、Issue #1000)
- [x] Overviewの表示中の印(行の背景色とaccessibility labelの「表示中」)は、表示中のセッションでtmuxのフォーカスのあるpane(`pane_active`かつ`window_active`)の行に付け、行の選択でも端末の中のpaneの移動でも観測で追従する。表示中でないセッションには付けない(2026-11-16、§13、Issue #1025。Issue #822の「見出しの下の最初の行」を置き換えた)
- [x] Viewerを開閉するショートカットは、同じ種類が開いていれば閉じ、別の種類なら置き換え、閉じていれば開く(2026-11-08)
- [x] Viewer Drawer(Code／Diff)と、Closeの確認・セッションを閉じる確認は、開いたセッションのディレクトリ(Project Rootかworktree)だけを対象にし、同じProjectのほかのworktreeやProject Rootのセッションへ切り替えている間は出さない(2026-11-20、§3.1、§3.4、§6.1、Issue #1027)
- [x] ショートカットの割り当てはアプリの設定画面で変更でき、既定へ戻せ、再起動後も引き継ぐ(2026-11-08)
- [x] ⌘⇧Nで、表示中のセッションと同じディレクトリ(Project Rootかそのworktree)にAgentも起動する新規セッションを開く。Agentを起動しない新規セッションのショートカットは今は置かない(2026-11-12、§3.1、§5.4、Issue #1002)
- [x] ⌘Spaceはシステム全体のホットキーで、どのアプリからでもこのアプリのメインwindowを前面に出し端末にフォーカスを渡す(2026-11-08)
- [x] ⌘Spaceは、メインwindowが今の仮想デスクトップで前面ならアプリを隠し、それ以外なら今の仮想デスクトップへメインwindowを移して前面に出す(2026-11-09、§5.4)
- [x] ⌘Spaceで隠すのはアプリ単位(`NSApp.hide`)とし、隠した後に出すと、ほかのアプリの裏にあったウィンドウを含めて隠す前の状態にすべて戻ることを受け入れる。最後に使ったウィンドウを出すのは、隠していない状態から出すときに限る(2026-12-16、§5.4、§5.5、Issue #1041)
- [x] 判断待ち(`Question`／`Permission`／`Error`)の検出は取りこぼしを避け、誤検出は1 poll分まで許容する
- [x] ターン開始直後の`Ready for Review`の先出しは、最小変化行数2の製品の設定での値(2.0秒pollingで443中4.7%、working区間のrecall 0.953)を許容する(2026-11-02)
- [x] Agent SkillsはReview独立sessionを含む4phase構成
- [x] Codexのハーネス連携はサポートしない。受理規則は変えず、Codexのpaneでは現在地・タスク完了が出ない(2026-11-08、§12.7)
- [x] 完了tokenにターンの開始時刻(エポックミリ秒)を持たせ、応答終了を最後に観測した時刻より前に始まったターンのtokenを完了として表示しない。解除の時点での読み直しは採らない。古い形は受理しない(2026-11-08、§12.7)
- [x] 判断待ちのままのAgentの入れ替わりは新しい遷移として通知し、同じ完了はpaneの移動をまたいで1回だけ通知し、通知の許可の状態を設定画面に出す(2026-11-08、§11.2)
- [x] Closeでは件名からbranchを決められないstashを別に数え、1件以上あるときだけ別の文言で知らせる(2026-11-09、§3.4)
- [x] 設定画面のショートカットに⌘を伴わないキーは割り当てられない(2026-11-09、§5.4)
- [x] Codexの起動時の更新の確認はPermission信号に含める(2026-11-09、§12.8)
- [x] 復号できないtmux session名の行はその行だけ飛ばして警告する(2026-11-09、§3.5)
- [x] Claude Codeの中断の後と履歴へ書くコマンドの後は、空の入力欄を確認して`Idle`とする。実行中とバックグラウンドの実行中は`Idle`としない(2026-11-09、§12.6)
- [x] 改行だけが残ったClaude Codeの入力欄は空欄とみなさない(2026-11-09、§12.6)
- [x] 導入順序は iPad → iPhone → Android → モバイルへのPush通知。作業PCのClientは後回し(2026-11-10、§20.8)
- [x] モバイルの主目的はPCと同等のターミナル操作で、CodeとDiffを見られることも機能に含める(2026-11-10、§20.4、§20.6)
- [x] iOS／iPadOSとAndroidはネイティブで別々に実装する(2026-11-10、§20.6)
- [x] モバイルの接続はTailscale上のSSH(Androidを含む)。Moshは運用してSSHの接続性が悪ければ検討する(2026-11-10、§20.6)
- [x] 当面はApple Developer Programに加入せず、無料のPersonal Teamで署名する(2026-11-10、§20.6)
- [x] iOS／iPadOSの端末部品はSwiftTerm。日本語は別の入力欄で変換して確定した文字だけを端末へ送り、Optionの組み合わせはアプリ側で直す(2026-11-10、§20.6、Gate 2のiPad)
- [x] iPadの日本語の入力欄は、確定ごとに文字を送り、空欄のReturnはEnterを送る。補助キーバーのボタンとショートカットで開閉する。欄が開いている間のEsc・Ctrl・矢印は、変換中はIME、それ以外は端末へ送る(2026-11-11、§20.6、Issue #807)
- [x] iOS／iPadOSのSSHはCitadelを使わず、SwiftNIO SSHを直接使う。iPadのアプリは`iOS/`にXcodeGenの`project.yml`で置く(2026-11-11、§20.6、Issue #806)
- [x] macOSのSyntax highlightingはHighlighterSwiftをやめ、同梱のhighlight.jsをJavaScriptCoreで直接呼ぶ(2026-11-09、§21、Issue #751)

# 付録B. 現在の推奨構成チェックリスト

- [ ] Swift 6／SwiftUIを正式採用 — PoC待ち
- [ ] iOS／iPadOSはSwiftUIで作る(SSHはSwiftNIO SSHに確定。§20.6)
- [ ] AndroidはKotlin + termlib + cbsshで作る — Android着手時に再評価(§20.6)
- [ ] モバイルのCodeとDiffは`hostctl`のJSONを各OSのネイティブ画面で表示する(§20.6)
- [ ] `window-size smallest`を維持し、モバイルは裏へ回ったらdetachする — Gate 2待ち(§20.7)
- [ ] tmux CLI Adapterを正式採用 — version検証待ち
- [ ] git CLI Adapterを正式採用 — output parsing設計待ち
- [ ] SQLite + GRDBを正式採用 — schema設計待ち
- [ ] ripgrep CLIを正式採用 — bundle／host依存方針待ち
- [ ] hostctl over SSH(起動中のHostのアプリへ問い合わせる窓口)を正式採用 — Gate 4待ち(§21.4)
- [ ] 端末と構造化データを別の経路にし、構造化データは常にSSHで`hostctl`から取る(§20.3)
- [ ] Project一覧・セッション・Overview・Diff snapshot・コメントをHostが持ち、Clientは`hostctl`で読み書きする。送信の可否はHostが判定する(§20.3、§20.4)
- [ ] 作業PCのClientは同じmacOSアプリで、libghosttyのsurfaceから`ssh`／`mosh`の外部CLIでattachする(§20.5)
- [ ] 初版のClientの操作範囲は一覧・attach・新規セッション・Code(モバイル)・Diff・コメントとし、Close・Active／Inactive・Projectの登録と解除はHostだけで行う(§20.3)
- [ ] 接続先は各機器で入力し、同期しない(§20.6)
- [ ] 作業PCのClientの`+ New Task`もモバイルと同じ扱いにし、sessionは`hostctl`を通してHostに作らせる(§3.1、§20.3)
- [ ] Androidの接続鍵もKeystoreで機器内に生成・保持し、外へ出さない(§20.6)
- [ ] permissive-only license policyを正式採用 — governance決定待ち
- [ ] 先頭8 KiBにNULバイトを含まずUTF-8で復号できないファイルはバイナリと区別し、`Open anyway`の確認を経て不正なバイトをU+FFFDに置き換えて表示する。文字コードは推定しない(§7.2、§7.3、Issue #247)
- [ ] `hostctl worktree open`の`--from-pane`で引き渡し元のpaneを記録し、Overviewで`Completed`／`Idle`のときだけ「引き渡し済み」の印を出す。記録の後に`Completed`／`Idle`を経た`Working`で解除し、記録はアプリの寿命だけ持つ(§3.1、§5.3、§13、§21.4、Issue #828)
- [ ] `hostctl project check`で、ディレクトリから解決したProjectが登録済みで利用可能か(`worktree open`と同じ条件。Project Rootとそのサブディレクトリも受け付ける)を読み取り専用で確かめる。確かめられないとき(アプリ不在・時間切れ・古い版)はSessionStart hookで知らせない(§3.1、§21.4、Issue #819)
- [ ] `hostctl worktree open`の`--purpose`でIssueのタイトルを渡し、アプリはセッションを作る前に検査して、新しく作ったセッションのpaneにだけ書く。作った後の書き込みの失敗は引き渡しを失敗にしない(§3.1、§21.4、Issue #837)
- [ ] Overviewのworktreeのセッションの見出しに、branchがマージ済みならタイトルの右に`arrow.triangle.merge`と「マージ済み」を出し、判定不能・未マージ・detached HEAD・既定branchのfirst-parentの列の上にある先端(列の上から作ったcommitの無いbranchとfast-forwardのmerge)では出さない。列の外のcommitから作ったbranchとfoxtrot mergeの後のbranchには、commitが無くても出る(Issue #913)。Closeの選択肢4は先端だけの使い回しを使わず判定し直す。判定不能も同じ先端の組では判定し直さず、重い判定はアプリ全体で1件ずつ回し、先端が変わった印はすぐ外す(§3.4、§5.3、§13、Issue #879)
- [ ] Agentも起動する新規セッションは、起動コマンドを対話シェルに打ち込み、tmux sessionを新しく作れたときだけ1回実行する。起動コマンドが未設定なら項目を無効にする — ユーザー確認待ち(§3.1、Issue #805)
- [ ] Project名の伏字は`•`3個に固定し、設定画面のProjectタブではProjectの一覧(伏せるチェックと並べ替え)を到達できないProjectの一覧より前に置く。伏せる箇所はOverviewの見出し、通知のタイトル、Projectのシートと確認で、Closeのシートは伏せたProjectではディレクトリ名だけを出す — ユーザー確認待ち(§13、Issue #1001・#1016)
- [ ] 選択中Projectの復元 — ユーザー確認待ち(§16.1)
- [ ] 同じディレクトリの2つ目以降のsession名の接尾辞を`-<n>`(作る時点の最大値+1、2〜9999)にする — ユーザー確認待ち(§3.5)
- [ ] Project移動とセッション移動のショートカットを、⌃Tab／⌃⇧Tabと同じく両端で循環させる — ユーザー確認待ち(§5.4)
- [ ] ショートカットはアプリの固定操作と編集の標準操作の組を予約し、別の操作との重複を拒否する。`.character`はASCIIの表示文字だけを許す(§5.4、Issue #624)
- [ ] Macのローカル通知の起動直後の基準とまとめ通知・前面時の判断待ちの抑止・要対応(種別不明)の通知・bundle外での無効化 — ユーザー確認待ち(§11.2)

- [ ] OverviewのProjectの見出しにProject Rootで新規セッション・Agentも起動する新規セッション(「新規セッションで Agent を起動 (Project Root)」)・InactiveのActive化・登録解除、セッションの見出しに同じディレクトリで新規セッション・Agentも起動する新規セッション(「新規セッションで Agent を起動」)・閉じる・最後なら§3.4のCloseを割り当てる。`+ New Task`はProjectの見出しの新規セッションに相当(§13、§25)
- [ ] Project Rootを先に、worktreeはActiveにした順(再起動後も保つ)、同じディレクトリは開いた順、paneはtmux上の順にする(§13、§25)
- [ ] 表示中のセッションに印を付け、Agentのいないセッションも選べる行として出す(§13、§25)
- [ ] worktreeのセッションの見出しとDiffの「対象」は作業ツリーのディレクトリ名にし、2つ目以降は既存の`名前 2`を使う(§5.3、§25)
- [ ] Diffの自動表示で、比較元が未決定・commitが未選択なら作らずに選ばせ、選び直した先で作れなければ直前のsnapshotを表示したまま理由を出し、読み込みや作成が失敗・中断したら次に開いたときに再試行する(§9.3、Issue #830)
- [ ] 過去のDiff snapshotを表示している間は最新へ戻る操作を出し、未送信コメントのバナーから開くsnapshotは表示中より古いもののうち最新のもの(無ければ最新)として、すべてのsnapshotへ辿れるようにする(§9.3、Issue #830)
- [ ] Diffの分岐元は、記録した`<ref>`の候補のうち、解決した完全名と正準等価で一致し、`for-each-ref refs/heads/ refs/remotes/`の一覧にUTF-8のバイト列で在る綴りだけを採る。近い綴りのrefには寄せず、`core.precomposeunicode=false`でrefがNFD・記録がNFCの組も分岐元が無いものとする(§9.1.1、Issue #842・#895)
- [ ] ウィンドウの細部: 「新規ウィンドウに切り出す」「既存のウィンドウに結合」の名前、ウィンドウの名前、最後に使ったウィンドウを対象にするショートカット・⌘Space・通知の抑止、ウィンドウごとのサイドバーの状態(§5.5、§25、Issue #1032。⌘Spaceで隠して出したときに隠す前の状態にすべて戻ることは2026-12-16に確定、付録A、Issue #1041)
- [ ] ⌃Tab／⌃⇧Tabと⌘↑／⌘↓は、最後に使ったウィンドウの中でProjectをまたいで、§13のProjectの順と固定の順で次／前のセッションへ移動する(§5.4、§25)
- [ ] Projectの並べ替えは、Projectタブの一覧の各行の上へ・下へのボタンで行い、行のドラッグは使わない — ユーザー確認待ち(§13、§25、Issue #1020)
- [ ] 全セッションの作業概要の右クリック一覧はOverviewと重複するため廃止する(§5.3、§25)
- [ ] Overviewのサイドバーの開閉状態と幅を再起動後も引き継ぐ(§13、§25)
- [ ] 目的が未入力の行はtmuxのpaneのtitleを`secondary`の色で既定の表示にし、表示中の印は行の背景色で示す(§13、Issue #794)
- [ ] 目的欄はクリックでは編集に入らずpaneへ移動し、編集は行の右クリックの「目的を編集」から始める(§13、Issue #797)
- [ ] 目的と現在地は1行で出して切れたままにし、全文は行の右クリックメニューに出して「目的をコピー」「現在地をコピー」を置く(§13、Issue #812)
- [ ] フォーカスのあるpaneに行が無いときとまだ観測できていないときは表示中の印をどの行にも付けず、Agentのpaneが1つも無いセッションではその行に付け、行を押してpaneを選べたら次の観測を待たずに印を移す(§13、§25、Issue #1025)
- [ ] Projectの見出しの開閉の印を常に出し、見出しの行のどこを左クリックしても開閉する(§13、Issue #822、Issue #826)
- [ ] Viewer Drawerの開閉と中身はディレクトリごとに持ち、同じディレクトリの複数のセッションで共有する。⌘⇧C／⌘⇧Dとメニューは表示中のセッションのディレクトリのDrawerだけを開閉し、並びと幅は全体で共通にする。Closeとセッションを閉じる確認は、別のセッションを表示している間は隠すだけで破棄せず、戻れば同じ段階で出す。対象のworktreeのセッションがもう無いとき(途中で止まったCloseの結果など)は、表示中のセッションによらず出す。Overviewで表示中でないセッションを閉じるときは、そのセッションへ表示を切り替えてから確認を出す(§3.4、§6.1、§13、§25、Issue #1027)

# 付録C. 参照先

- [Ghostty license](https://github.com/ghostty-org/ghostty/blob/main/LICENSE)
- [Ghostling: minimal libghostty C API example](https://github.com/ghostty-org/ghostling)
- [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm/blob/main/LICENSE)
- [tmux](https://github.com/tmux/tmux)
- [SwiftNIO SSH](https://github.com/apple/swift-nio-ssh)
- [GRDB.swift](https://github.com/groue/GRDB.swift)
- [ripgrep licensing FAQ](https://github.com/BurntSushi/ripgrep/blob/master/FAQ.md#how-is-ripgrep-licensed)
- [Tree-sitter license](https://github.com/tree-sitter/tree-sitter/blob/master/LICENSE)
- [Mosh](https://github.com/mobile-shell/mosh)
