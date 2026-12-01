# 临时公司：邮箱注册、安全防护与分布式存储接入说明

## 当前网站做到了什么

`temporary_company_secure.html` 已加入邮箱注册/登录表单、密码长度检查、注册/登录切换、Turnstile 组件加载逻辑，以及安全和分布式存储架构说明。默认使用占位配置，因此以演示模式运行：**不会创建账号、不会发送邮件、不会把密码存到浏览器**。

这是有意设置的安全边界：没有你的第三方服务项目和密钥，就不能声称邮箱注册已真正上线。把真实密钥写进静态 HTML 也不是安全做法。

## 推荐架构（不需要自备服务器）

### 1. 邮箱账号与认证：Supabase Auth

Supabase 托管认证服务负责密码处理、验证邮件、登录会话和密码重置。网站只通过公开的 publishable/anon key 调用 Auth API；绝不能把 `service_role` 或 secret key 放进 HTML、前端 JavaScript、Git 仓库或公开文件。

建议设置：

- Authentication → Sign In / Providers → Email：启用 Email。
- 打开 Confirm email；未验证邮箱不能完成首次登录。
- 将一次性验证码/链接有效期设为 3600 秒或更短。
- 配置自有 SMTP 邮件服务与可信发件域名。Supabase 内置邮件发送适合试用：官方文档说明默认服务有严格发送限制，生产应使用自定义 SMTP。
- Authentication → Attack Protection / CAPTCHA：启用 Cloudflare Turnstile，并配置 Site key 和 Secret key。
- 在 Supabase Auth 的 rate limits 中保留或调低注册、登录、验证和密码重置频率限制；观察 429 与异常流量。
- 正式上线前开启 MFA（至少给管理员/负责人），检查邮件模板和回调 URL。

### 2. 反机器人与恶意请求

推荐组合：

- Supabase Auth 端的 CAPTCHA 集成：登录、注册和找回密码提交都带 CAPTCHA token；由认证服务验证 token。
- Supabase Auth 内建频率限制：限制按 IP / 用户发起的注册、登录、验证码和邮件请求。
- Cloudflare：绑定正式域名后再启用 WAF、DDoS 防护和合适的速率限制规则。
- 数据库启用 RLS（Row Level Security）：不能只在前端隐藏按钮。每次读写都要由数据库验证用户是否为公司负责人或正式成员。
- 后台审计：记录项目创建、招募关闭、成员审批、权限变更、文件访问和举报处理。
- 安全操作：不泄露账号是否存在；限制密码重置频率；管理员启用 MFA；依赖服务密钥保存在托管平台的 Secrets 环境变量中。

注意：Turnstile 只是一层防护，不能保证“绝对防攻击”。Cloudflare 的 Turnstile 文档明确要求服务器端 Siteverify 验证；Supabase 与 Turnstile 集成时应在 Supabase Dashboard 配好 CAPTCHA provider 与 secret，不应只在网页放一个前端控件。

### 3. 数据存储：混合式，而不是把一切扔进区块链

一个社交协作网站包含账号、项目检索、申请审核、任务状态、消息、附件等多种数据。把所有内容放在公共区块链或 IPFS 会使权限、更新、删除和搜索更困难，也可能泄露个人隐私。

建议分层：

| 数据 | 存放位置 | 原因 |
|---|---|---|
| 邮箱、密码验证、会话 | Supabase Auth | 私密认证数据，不应上链或放公共 IPFS |
| 项目、成员、申请、任务索引 | Supabase Postgres + RLS | 需要快速查询、更新和权限检查；托管，不需要自购服务器 |
| 团队文件、图片、成果包 | 浏览器端先加密，再上传 IPFS | 内容寻址，CID 可跨不同网关/节点获取 |
| 重要长期归档 | Filecoin 存储交易或多家 pinning 服务 | 为文件安排更长期的存储和多副本 |
| 链上哈希/公开证明（可选） | 区块链 | 只记录必要的公开校验信息，不放个人资料和私密内容 |

IPFS 不是“上传一次就永久保存”。需要节点 pinning，避免内容被垃圾回收；官方文档指出，第三方 pinning 服务也可能停止服务，因此重要内容需要多处固定、定期检查和备份。Filecoin 存储涉及存储提供者、存储期限和费用安排，也不是免费无限硬盘。

**隐私底线：** 邮箱、密码、验证码、私聊明文、证件和私人合同不能放到公共 IPFS / 链上。对于团队文件，应在用户设备上用 AES-GCM 加密后再上传；只将 CID 存进数据库。解密密钥应采用端到端分享设计，不能把密钥和密文放在同一个公开位置。丢失密钥意味着可能无法恢复文件，因此需明确密钥恢复方案。

## 一次性配置步骤

1. 在 Supabase 创建一个新 Project，保存 Project URL 和 publishable/anon key。
2. 在 Authentication 启用 Email 与 Confirm email，设置邮件模板和允许的回调 URL。
3. 配置自己的 SMTP 邮件发送服务；测试邮箱确认和密码重置邮件。
4. 创建 Cloudflare Turnstile widget。把 Site key 和 Secret 配置到 Supabase Auth CAPTCHA；Site key 填入网页配置，Secret 只填 Supabase Dashboard，绝不可写进网页。
5. 在 `temporary_company_secure.html` 底部 `CONFIG` 中替换三个占位值：`supabaseUrl`、`supabaseAnonKey`、`turnstileSiteKey`。只填公开 URL / publishable key / site key，不填任何 secret。
6. 在 Supabase SQL Editor 执行同目录的 `supabase_schema.sql`。上线前应由开发者审查 RLS 策略和业务规则。
7. 把网页部署到 HTTPS 域名（例如静态网站托管平台），不要长期用 `file://` 本地打开；在 Supabase Auth URL Configuration 中设置正确 Site URL 与 Redirect URLs。
8. 用两个不同邮箱做端到端测试：注册 → 收到邮件 → 验证 → 登录 → 创建团队 → 申请加入 → 负责人审核 → 成员访问。
9. 再创建 Pinata 等 IPFS pinning 服务账号。先用无敏感测试文件验证上传/取回，再实现客户端加密和服务端签发上传凭证。服务端 token 放 Edge Function Secrets，浏览器不可见。
10. 对重要文件至少使用两个独立存储提供者或 pinning 位置；设置定期 CID 可用性检查和 Filecoin 归档期限提醒。

## 本包中的文件

- `temporary_company_secure.html`：更新后网页。无服务密钥时可作为交互演示；填入配置并部署后才会尝试真实 Supabase 邮箱注册/登录。
- `supabase_schema.sql`：MVP 的基础表结构与 RLS 策略示例，包含申请通过后创建成员记录的 RPC。
- `部署与安全配置说明.md`：服务配置、架构选择、隐私边界和上线步骤。

## 仍未自动完成的事项

- 尚未替你创建 Supabase、Cloudflare、SMTP 或 IPFS 服务账号。
- 尚未获得项目 URL、公开 key、Turnstile site key，因此真实邮件注册尚未开启。
- 当前网页还没有实现文件加密上传、Pinata 上传凭证、IPFS 检索、Filecoin 续约、任务/聊天实时同步。
- SQL 是可供开发起步的示例，需要针对上线业务做进一步审查、测试和备份方案。
