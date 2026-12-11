# QRG 协作入口

- 维护公开 Sites、Python 自部署 Web／API 和共用 CLI。保留 `Sources/` 的早期 Mac GUI 源码与资料。若用户明确要求修改旧 GUI，按任务选择实际构建和验收。
- [维护手册](MAINTENANCE.md) 拥有模块入口、业务与 HTTP 契约、语言、CLI、本机与服务器部署、Sites 和验证步骤。只读取受影响章节。README 面向使用者，保持八种语言、实际截图和对应在线入口同步。
- 按实际改动选择检查。Python Web 用 `./script/test-web`，Sites 用 `npm run test:sites`，界面回归使用 Playwright 管理的独立 Headless Shell。文档与宣传图核对本地链接、图像和内容。构建、浏览器回归、签名、真机扫码和公开发布分别报告。
- Sites 在浏览器内生成和识别，保持和 Python 版的导入、裁剪、容量、撤销与导出契约。保持两种部署的数据边界。站点发布复用 `.openai/hosting.json` 中的身份。普通 Git 推送沿用全局规则。
