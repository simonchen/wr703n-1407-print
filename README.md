# wr703n-1407-print
Openwrt barrier breaker 14.07 for wr703n + p910nd printing function

## TP-Link TL-WR703N v1 定制打印服务器固件 (OpenWrt Barrier Breaker 14.07 / Linux 3.10.49)

专为 4MB Flash / 32MB RAM 经典神机 **TL-WR703N v1** 云端定制编译的轻量化 USB 网络打印服务器固件，精简了冗余拨号（PPPoE）与 IPv6 协议栈，刷入后可写 JFFS2 可用空间高达 **~900 KB**。

### 1. 发布附件说明
* **`openwrt-ar71xx-generic-tl-wr703n-v1-squashfs-sysupgrade.bin` (2.88 MB)**：适用于已刷入 OpenWrt 或 Breed 不死鸟引导的设备直接升级（升级时请**取消勾选“保留配置”**）。
* **`openwrt-ar71xx-generic-tl-wr703n-v1-squashfs-factory.bin` (3.75 MB)**：适用于仍运行 TP-Link 原厂固件的设备通过网页后台首次直刷。
* **`wr703n-14.07-packages.tar.gz` (114 KB)**：本次同步编译产出的 `kmod-usb-printer`、`p910nd`、`luci-app-p910nd` 等相关独立 `.ipk` 安装包。
* **`wr703n-14.07-dl-cache.tar` (318 MB)**：本次云编译实测跑通的全量 `dl/` 第三方源码依赖压缩包缓存（含 `linux-3.10.49.tar.xz`、`ath10k-firmware` 等全网已失效稀缺归档），解压至源码树根目录即可实现 **100% 离线复现编译**。

### 2. 内置特性与定制修复
* **开箱即用**：已直接内置 `kmod-usb2`、`kmod-usb-printer`、`p910nd` 及中文版 `luci-app-p910nd`（Web 后台 **服务 -> p910nd - 打印服务器**），无需额外安装插件。
* **修复 `p910nd` 重启多进程残留问题**：已向 `/etc/init.d/p910nd` 的 `stop_service()` 注入 `kill -9 $(ps | awk '/\/usr\/sbin\/p910[0-9]d/ && !/awk/ {print $1}') 2>/dev/null` 清理补丁，彻底解决修改配置或多次重启服务时旧版 `p9100d` 进程叠加抢占 `9100` 端口的通病。

### 3. 快速使用提示
1. 接入 USB 打印机并开机，确认系统生成 `/dev/usb/lp0` 设备节点；
2. 在后台 **服务 -> p910nd** 中勾选 **启用**，设备填 `/dev/usb/lp0`，端口填 `0`（即 TCP `9100`），绑定接口选 `未指定（unspecified）`，建议**取消勾选“双向模式”**以防老款打印机回传阻塞队列；
3. 若 WR703N 通过 Wi-Fi 客户端模式（WWAN）接入主路由，请前往 **网络 -> 防火墙 -> 通信规则** 放行 TCP `9100` 端口的入站流量；
4. 电脑端添加标准 TCP/IP 网络打印机（Raw 协议，端口 `9100`）并选择对应打印机型号驱动即可开始打印。

---

# OpenWrt Barrier Breaker (14.07) 历史源码、Feeds 与依赖包归档清单

由于 OpenWrt Barrier Breaker (14.07) 发布于 2014 年，官方原有的 `git.openwrt.org` 代码仓库已下线或迁移，`archive.openwrt.org` 及部分上游个人站点（如 `lwfinger.com`、`w1.fi` 的明文协议、旧版 `kernel.org` 等）也因协议过时（TLS 1.0/1.1 淘汰）或站长离世而无法在老旧编译环境（Ubuntu 14.04）中直接拉取。

本清单整理了目前在 GitHub 上仍完整保留、可正常替代且建议 **Fork 永久保存** 的核心源码仓库与 `dl/` 依赖包归档库。

---

## 一、 核心源码与 Feeds 扩展仓库清单（建议全部 Fork）

在构建 14.07 固件时，需要将 `feeds.conf` 指向以下对应历史分支（注意分号后的分支名称不可省略）：

| 组件名称 | 用途说明 | GitHub 替代仓库地址 | 指定分支 | 备注 |
| :--- | :--- | :--- | :--- | :--- |
| **OpenWrt 14.07 主源码** | 核心构建系统、Linux 3.10.49 内核、基础驱动（含 `kmod-usb-printer`） | `https://github.com/zioproto/Barrier_Breaker.git` | `barrier_breaker` | 100% 镜像自当年官方 `git.openwrt.org/14.07/openwrt.git` |
| **packages 源** | 常用系统工具与扩展软件包 | `https://github.com/openwrt/packages.git` | `for-14.07` | OpenWrt 官方组织保留的 14.07 历史分支 |
| **luci 源** | Web 管理界面（含 `luci-app-p910nd`） | `https://github.com/openwrt/luci.git` | `luci-0.12` | OpenWrt 官方组织保留的 0.12 历史分支 |
| **routing 源** | 路由协议与网格网络相关包 | `https://github.com/openwrt-routing/packages.git` | `for-14.07` | 官方路由扩展组织保留的历史分支 |
| **telephony 源** | 语音与通信相关软件包 | `https://github.com/openwrt/telephony.git` | `for-14.07` | 官方保留的历史分支 |
| **management 源** | 设备远程管理相关软件包 | `https://github.com/openwrt-management/packages.git` | `for-14.07` | 官方管理扩展组织保留的历史分支 |
| **oldpackages 源** | 早期剥离的经典软件包（**含 `p910nd` 打印服务主程序**） | `https://github.com/RedSnake64/openwrt-oldpackages.git` | 默认分支 | 官方已删除该库，此为社区完整镜像（必 Fork） |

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

### 编译 WR703N (ar71xx) 实测必须预下载的失效包列表 (GitHub 归档库 `jslink/openwrt-trunk-dl`)

| 源码压缩包文件名 | 所属组件 | 原始地址失效原因 |
| :--- | :--- | :--- |
| `linux-3.10.49.tar.xz` | Linux 内核源码 | OpenWrt 归档站移除，Ubuntu 14.04 旧版 `wget` 无法连接现代 `kernel.org` HTTPS |
| `linux-firmware-2014-06-04-7f388b4885cf64d6b7833612052d20d4197af96f.tar.bz2` | `mac80211` 无线固件 | Ubuntu 14.04 旧版 `git` (`gnutls`) 无法与 `git.kernel.org` 完成 TLS 握手 |
| `ath10k-firmware-38eeda3ae6f90fde5546bdd48ee4ff3090f238c0.tar.bz2` | `ath10k` 无线固件 | 原个人仓库 `kvalo/ath10k-firmware.git` 已下架/私有化 |
| `broadcom-wl-5.100.138.tar.bz2` | 博通无线驱动固件 | 原站点 `https://lwfinger.com` 因开发者 Larry Finger 于 2024 年逝世而关闭（不预下载会超时干等 6 分钟） |
| `hostapd-2014-06-03.tar.bz2` | 无线认证守护进程 | `w1.fi` 服务器已关闭明文 `git://` (9418) 端口 |
| `uhttpd-2014-06-11-dabd7dea6445aaa0e5b8d9add1872fa7393b3a85.tar.gz` | LuCI Web 服务器 | 原 `uhttpd2.git` 已更名为 `uhttpd.git`，通过域名重定向自动现打包即可（**切勿用 `08-25` 归档包直接改名覆盖，会导致内部解压目录名不匹配报错**） |
| `p910nd-0.95.tar.bz2` | USB 打印服务器主程序 | 建议同步预下载以防 SourceForge 旧版 TLS 握手异常 |

---

## 四、 编译环境关键注意事项

1. **编译器版本隔离**：必须使用 **Ubuntu 14.04**（GCC 4.8）Docker 容器进行编译，现代 Linux（Ubuntu 22.04/24.04）的 GCC 11+ 会导致大量旧版 C 代码与主机工具链（`gcc-linaro-4.8`、`uClibc-0.9.33.2`）编译报错。同时在 GitHub Actions 中不能将 `container: ubuntu:14.04` 写在 Job 顶层（否则内置的 Node.js 运行时会因容器内 `glibc 2.19` 过旧而崩溃），必须通过 `docker run` 在编译步骤中独立启动容器。
2. **必须使用非 Root 普通用户编译（`non-root` 铁律）**：OpenWrt 14.07 的 `prereq-build` 构建检查对 `root` 用户做了硬拦截（仅传 `FORCE=1` 或 `FORCE_UNSAFE_CONFIGURE=1` 仍会被子进程吞掉）。在 Docker 容器内完成依赖安装与代码准备后，必须创建普通用户并移交目录所有权再切换身份执行编译：
   ```bash
   useradd -m -s /bin/bash builder
   chown -R builder:builder /work
   su - builder -c "cd /work/openwrt && make -j\$(nproc) FORCE=1 V=s"
   ```
3. **单线程预下载源码包**：执行源码下载时必须使用单线程 `make download V=s`（**不可加 `-j` 多线程参数**），否则 `toolchain/gcc` 的三个阶段会并发校验同一个 `.md5sum` 临时文件并引发竞争删除报错。
4. **核心仓库路径拍平规则**：2014 年部分系统核心组件（如 `procd`、`rpcd`、`iwinfo`）位于 `git.openwrt.org/project/luci2/` 子目录下，迁移至 GitHub 后统一平铺在 `openwrt` 组织根目录，替换 `Makefile` 地址时需将 `/luci2/` 替换为 `/`（例如 `https://github.com`）。

---

## 五、 致敬开源基石：OpenWrt 与 Linux 无线生态核心贡献者名录

在复现与编译 OpenWrt Barrier Breaker (14.07) 的过程中，我们拉取并依赖了众多十余年前编写的核心基础库与驱动组件。正是这些来自世界各地的开发者（包括部分已故的开源先驱），用极其克制、精炼的代码，让 4MB Flash / 32MB RAM 的经典硬件在十几年后依然能够稳定服役。特此在文档末尾记录并致敬他们的贡献：

### 1. 已故开源先驱（In Memoriam）

* **Larry Finger（拉里·芬格，1940 – 2024）**
  * **国籍 / 背景**：美国（华盛顿卡内基科学研究所退休矿物学家、晶体学家，稀有矿物“芬格石” Fingerite 以其命名）。
  * **核心贡献**：年过六旬退休后自学 C 语言并投身 Linux 内核无线驱动逆向工程，生前向 Linux 内核主线提交了超过 1,460 个补丁。几乎单枪匹马撑起了早期博通（Broadcom `b43`）与瑞昱（Realtek `rtlwifi`、`rtl8188eu`、`rtw88`、`rtw89`）的 Linux 开源驱动生态，让无数外接 USB 无线网卡得以在 Linux 与 OpenWrt 下免驱或编译运行。
  * **与 14.07 编译的关联**：本固件编译流程中所需的 `broadcom-wl-5.100.138.tar.bz2` 固件包，早期即托管于其个人自费维护的服务器 `lwfinger.com` 上（2024 年 6 月 21 日老爷子以 84 岁高龄逝世后，原个人网站关闭，现已通过归档镜像接力保存）。

---

### 2. 依然活跃在一线的核心架构师与维护者

* **Felix Fietkau（网名：`nbd`）**
  * **国籍 / 背景**：德国，OpenWrt 项目最核心的架构师与灵魂人物之一（自 2004 年高中时期便加入开发）。
  * **核心贡献**：
    * **OpenWrt 现代轻量化基石**：为了在 4MB/32MB 极限小内存路由器上实现高性能与低开销，从零设计并编写了整个 OpenWrt 最底层的核心基础设施——`libubox`（基础 C 工具库）、`ubus`（进程间通信总线）、`procd`（现代初始化与进程管理器）、`netifd`（网络接口守护进程）以及 `uhttpd`（轻量级 Web 服务器）。
    * **Linux 无线驱动与卸载**：主导将 `mac80211` 无线协议栈移植入 OpenWrt，编写并维护联发科开源无线驱动 `mt76`，长期推动无线空口队列调度（AQL）与硬件流表卸载技术。
  * **与 14.07 编译的关联**：14.07 源码中大量核心库早期直接托管于其个人服务器 `nbd.name`，现已全部并入 GitHub 官方 `openwrt` 组织永久归档。

* **Jouni Malinen**
  * **国籍 / 背景**：芬兰，Linux 无线安全与认证协议栈核心开发者（长期任职于高通 Qualcomm）。
  * **核心贡献**：`hostapd`（AP 热点认证守护进程）与 `wpa_supplicant`（无线客户端认证程序）的创始人及首席维护者。二十余年来独立维护着从 WEP、WPA/WPA2 到 WPA3（SAE）、802.11r（快速漫游）、802.11w（管理帧保护 PMF）的全部复杂状态机，是整个 Linux 与 OpenWrt 无线安全认证的唯一底层支柱。
  * **与 14.07 编译的关联**：14.07 所需的 `hostapd-2014-06-03.tar.bz2` 即源于其维护的 `w1.fi` 代码库。

* **Dave Täht（戴夫·塔特） & Toke Høiland-Jørgensen & Eric Dumazet**
  * **国籍 / 背景**：分别来自美国（Bufferbloat 项目联合创始人）、丹麦（红帽内核网络工程师）与法国（谷歌 Linux 内核网络核心维护者）。
  * **核心贡献**：
    * **消除缓冲区膨胀（Bufferbloat）**：Dave Täht 发起并主导了基于 OpenWrt 的试验项目 **CeroWrt**，推动解决了路由器高负载下延迟暴增的行业难题。
    * **公平队列与无线空口调度**：Eric Dumazet 编写了 Linux 内核的 `FQ`（Fair Queue）与 `FQ-CoDel` 公平队列可控延迟算法；Toke Høiland-Jørgensen 与 Felix Fietkau 联手将其引入 Linux 无线 `mac80211` 子系统（实现 Airtime Fairness 无线空口时间公平调度），彻底终结了老旧慢速设备拖垮整个无线局域网的现象，并催生了 OpenWrt 著名的 SQM 智能流控套件。

### 3. 默默守护历史依赖的归档贡献者（Digital Archivists）

* **jslink（GitHub 归档库 `jslink/openwrt-trunk-dl` 维护者）**
  * **核心贡献**：在 GitHub 上完整备份并保留了 2014 年 OpenWrt Barrier Breaker / Trunk 时期的海量上游源码压缩包（`dl/` 目录镜像）。
  * **与 14.07 编译的关联**：由于十余年前的部分上游个人服务器关闭或旧版 TLS 协议被现代服务器淘汰（如 `linux-3.10.49`、`linux-firmware`、`ath10k-firmware`、`broadcom-wl`、`hostapd`、`uhttpd` 等），正是依靠这份个人归档镜像仓库的接力保存，才使得 Barrier Breaker 14.07 在十几年后的今天依然能够实现全自动云端复现编译。

---

> *“石头与泥板上的文字能保存五千年，而数字时代的开源遗产则需要每一代开发者通过 Fork 与归档去接力守护。”*
