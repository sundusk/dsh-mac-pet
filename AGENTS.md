# DeepSeek Harness 源码参考

官方源码仓库：https://github.com/deepseek-ai/deepseek-harness

为本项目新增或修改功能时，如果不清楚 DeepSeek Harness 是否支持所需能力，应主动查阅官方源码及相关接口后再判断。注意核对目标 Harness 版本；仓库最新代码与用户安装版本可能不同，无法验证时应说明不确定性。

# 本地安装交付

用户要求在本机安装或更新 DSH Pet，或明确要求发版包含本地安装时：

1. 从当前源码重新构建应用，确认构建成功，避免安装旧的 `dist/DSH Pet.app`。安装前验证新应用包。
2. 使用项目安装流程替换正式安装版本。安装成功后，清理 `/Applications`、`~/Applications` 和本项目 `dist` 中已知的重复 DSH Pet 应用，只保留一个正式安装副本。保留宠物数据和 Harness 配置。
3. 启动已安装的应用，核对实际运行路径和安装内容与新构建一致；报告未完成的检查或安装失败，不能仅凭构建成功声称安装完成。
4. 如果桥接插件有相关变更，还要检查对应 Harness 的插件更新和加载状态；不得擅自停止或重启 Harness 会话。

普通代码修改、仅提交或上传 GitHub，不自动替换本机应用。发布到 GitHub Release 是独立操作，需用户明确要求。

# npm 发布与国内镜像同步

每次将 `dsh-mac-pet` 发布到 npm 后，必须完成以下步骤：

1. 主动向 `https://registry.npmmirror.com/-/package/dsh-mac-pet/syncs` 发送 PUT 请求，提交 JSON `{"sync_upstream":true}`。使用返回的任务 ID 查询同一路径下的 `/<任务 ID>`，等待同步成功。
2. 分别显式指定 npm 官方源（`https://registry.npmjs.org/`）和国内镜像源（`https://registry.npmmirror.com/`），优先使用 Harness 自带的 pnpm 查询裸包名和本次发布的精确版本。确认两个源的 `latest` 均指向预期最新版，且都能查到本次发布版本。
3. 为每个源使用独立空缓存，通过 `npm pack dsh-mac-pet@latest --ignore-scripts` 实际下载安装包，核对包名、版本和两个源的文件哈希。发布到 `latest` 时还须与本次发布的 tarball 逐字节比对。
4. 如遇同步延迟或旧缓存，间隔重试。只有两个源都验证通过，才能报告发布验证完成。若仍失败，明确说明官方发布状态、镜像同步状态和未通过的检查。
