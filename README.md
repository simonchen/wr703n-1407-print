# wr703n-1407-print
Openwrt barrier breaker 14.07 for wr703n + printer function

# OpenWrt Barrier Breaker (14.07) 历史源码、Feeds 与依赖包归档清单

由于 OpenWrt Barrier Breaker (14.07) 发布于 2014 年，官方原有的 `git.openwrt.org` 代码仓库已下线或迁移，`archive.openwrt.org` 及部分上游个人站点（如 `lwfinger.com`、`w1.fi` 的明文协议、旧版 `kernel.org` 等）也因协议过时（TLS 1.0/1.1 淘汰）或站长离世而无法在老旧编译环境（Ubuntu 14.04）中直接拉取。

本清单整理了目前在 GitHub 上仍完整保留、可正常替代且建议 **Fork 永久保存** 的核心源码仓库与 `dl/` 依赖包归档库。

---

## 一、 核心源码与 Feeds 扩展仓库清单（建议全部 Fork）

在构建 14.07 固件时，需要将 `feeds.conf` 指向以下对应历史分支（注意分号后的分支名称不可省略）：

| 组件名称 | 用途说明 | GitHub 替代仓库地址 | 指定分支 | 备注 |
| :--- | :--- | :--- | :--- | :--- |
| **OpenWrt 14.07 主源码** | 核心构建系统、Linux 3.10.49 内核、基础驱动（含 `kmod-usb-printer`） | `https://github.com` | `barrier_breaker` | 100% 镜像自当年官方 `git.openwrt.org/14.07/openwrt.git` |
| **packages 源** | 常用系统工具与扩展软件包 | `https://github.com` | `for-14.07` | OpenWrt 官方组织保留的 14.07 历史分支 |
| **luci 源** | Web 管理界面（含 `luci-app-p910nd`） | `https://github.com` | `luci-0.12` | OpenWrt 官方组织保留的 0.12 历史分支 |
| **routing 源** | 路由协议与网格网络相关包 | `https://github.com` | `for-14.07` | 官方路由扩展组织保留的历史分支 |
| **telephony 源** | 语音与通信相关软件包 | `https://github.com` | `for-14.07` | 官方保留的历史分支 |
| **management 源** | 设备远程管理相关软件包 | `https://github.com` | `for-14.07` | 官方管理扩展组织保留的历史分支 |
| **oldpackages 源** | 早期剥离的经典软件包（**含 `p910nd` 打印服务主程序**） | `https://github.com` | 默认分支 | 官方已删除该库，此为社区完整镜像（必 Fork） |

---

## 二、 系统核心底层库迁移映射表（`git.openwrt.org/project/` 替代）

14.07 源码的 `Makefile` 中大量引用了 `http://openwrt.org` 和 `git://nbd.name/xxx.git`（OpenWrt 核心架构师 Felix Fietkau 的个人服务器）。这些仓库均已迁移至 GitHub 的 `openwrt` 官方组织下，且可通过精确的 Commit Hash 100% 还原 2014 年的代码快照：

* **通用域名替换规则**：
  * `http://openwrt.org` $\rightarrow$ `https://github.com/openwrt/`
  * `https://openwrt.org` $\rightarrow$ `https://github.com/openwrt/`
  * `git://nbd.name/` $\rightarrow$ `https://github.com/openwrt/`
* **名称发生变更的特殊仓库**：
  * `uhttpd2.git` $\rightarrow$ 已在官方组织下合并重命名为 `https://github.com`

---

## 三、 上游失效源码包（`dl/` 目录）救命归档仓库

部分 2014 年的第三方底层压缩包因上游网站关闭或旧版 `wget`/`git` 无法完成现代 HTTPS/TLS 握手，无法在 `make download` 阶段自动下载，必须预先放入 `openwrt/dl/` 目录。

* **强烈建议 Fork 的全量 `dl/` 归档库**：
  * 仓库地址：`https://github.com`
  * 说明：完整保存了 2014 年 Barrier Breaker / Trunk 时期的绝大多数上游源码压缩包（`raw/master/` 下可直接按文件名下载）。

### 编译 WR703N (ar71xx) 实测必须预下载的失效包列表

| 源码压缩包文件名 | 所属组件 | 原始地址失效原因 |
| :--- | :--- | :--- |
| `linux-3.10.49.tar.xz` | Linux 内核源码 | OpenWrt 归档站移除，Ubuntu 14.04 旧版 `wget` 无法连接现代 `kernel.org` HTTPS |
| `linux-firmware-2014-06-04-7f388b4885cf64d6b7833612052d20d4197af96f.tar.bz2` | `mac80211` 无线固件 | Ubuntu 14.04 旧版 `git` (`gnutls`) 无法与 `git.kernel.org` 完成 TLS 握手 |
| `ath10k-firmware-38eeda3ae6f90fde5546bdd48ee4ff3090f238c0.tar.bz2` | `ath10k` 无线固件 | 原个人仓库 `kvalo/ath10k-firmware.git` 已下架/私有化 |
| `broadcom-wl-5.100.138.tar.bz2` | 博通无线驱动固件 | 原站点 `https://lwfinger.com` 因开发者 Larry Finger 于 2024 年逝世而关闭（不预下载会超时干等 6 分钟） |
| `hostapd-2014-06-03.tar.bz2` | 无线认证守护进程 | `w1.fi` 服务器已关闭明文 `git://` (9418) 端口 |
| `uhttpd-2014-06-11-dabd7dea6445aaa0e5b8d9add1872fa7393b3a85.tar.gz` | LuCI Web 服务器 | 原 `uhttpd2.git` 仓库名已变更为 `uhttpd.git` |
| `p910nd-0.95.tar.bz2` | USB 打印服务器主程序 | 建议同步预下载以防 SourceForge 旧版 TLS 握手异常 |

---

## 四、 编译环境关键注意事项

1. **编译器版本隔离**：必须使用 **Ubuntu 14.04**（GCC 4.8）Docker 容器进行编译，现代 Linux（Ubuntu 22.04/24.04）的 GCC 11+ 会导致大量旧版 C 代码与主机工具链（`gcc-linaro-4.8`、`uClibc-0.9.33.2`）编译报错。
2. **Root 权限环境变量**：在 Docker 容器内以 `root` 编译时，必须声明 `export FORCE=1` 和 `export FORCE_UNSAFE_CONFIGURE=1`，否则会被 OpenWrt 构建系统拦截。
3. **单线程预下载**：执行源码下载时必须使用单线程 `make download V=s`（**不可加 `-j` 多线程参数**），否则 `toolchain/gcc` 的三个阶段会并发校验同一个 `.md5sum` 临时文件并引发竞争删除报错。
