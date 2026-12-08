"""Detailed architecture page template: copy, rename, then replace T_KO, T_EN and the layout in landscape().

Use it when the request says "상세 아키텍처" (references/detailed-architecture.md). The page shows one system at
component level: where each part runs (outside AWS, the Region, the VPC and its subnets), the numbered path of
the data, the network element each path crosses and its charge, a measured value next to the step it belongs to,
and three panels for what a map cannot show.

The example content is the figure this layout was first drawn for: method B of a comparison post, an open-weight
model (Amazon Ergo) served on a GPU node of an existing EKS cluster, tested in the Oregon Region on 2026-12-05.
Left: what comes from outside AWS. Middle: the model store. Right: the VPC of the cluster with the sync Job,
Karpenter and the GPU node (Pod, init container, engine container, NVMe volume, GPUs, API). Replace every name
and value with the ones of the system being drawn, taken from its manifests, templates and logs.

Text: T_KO and T_EN hold the same keys, and FIG_LANG=en picks the English set, so one module gives both figures.
Colors: slate for neutral frames, network elements and the path that runs once, orange for the path that repeats
and for key numbers, yellow for storage. The green and blue of the subnet marks come from the official AWS group
icons only. Boxes are colored by their border and a faint fill, with no accent bar on an edge.
No environment identifier goes into a figure: no account ID, ARN, bucket, cluster, role, node or subnet name.
"""
import os

from infokit import (CODE_FAMILY, THEMES, Doc, badge, card, cw, dot_list, footer_note, header, rw, tag,
                     wrap_balanced)

X0, X1 = 48, 1872          # left and right edge of the body
W = X1 - X0
LANG = os.environ.get("FIG_LANG", "ko")   # "ko" or "en"

# The neutral color of frames, network elements and the one-time path. A new color needs both themes and its F twin.
THEMES["dark"].update(slate="#A6ABBE", slateF="#A6ABBE")
THEMES["light"].update(slate="#5F6B7A", slateF="#8A94A2")

S3 = "service/Amazon-Simple-Storage-Service"
EKS = "service/Amazon-Elastic-Kubernetes-Service"
EC2 = "service/Amazon-EC2"
IAM = "service/AWS-Identity-and-Access-Management"
CFN = "service/AWS-CloudFormation"
REGION = "group/Region_32"
VPC = "group/Virtual-private-cloud-VPC_32"
PUB = "group/Public-subnet_32"
PRIV = "group/Private-subnet_32"
NET = "resource/Internet"
SPOT = "group/Spot-Fleet_32"
POD = "category/Containers"
DISK = "resource/Disk"
GPU = "category/Compute"
API = "resource/Generic-Application"
GEAR = "resource/Gear"

REPO = "Amazon-FMR/Ergo"
IMAGE = "lmsysorg/sglang:ergo"
INSTANCE = "p6-b200.48xlarge"
PREFIX = "models/Ergo/"
HOSTPATH = "/mnt/k8s-disks/0/ergo"

T_KO = dict(
    title="방법 B의 상세 아키텍처: 오픈웨이트 적재에서 API 응답까지",
    sub_en="Sync once, then every new node reads from S3",
    sub_ko="회색 화살표는 한 번만 하는 적재, 주황 화살표는 노드가 시작될 때마다 반복되는 경로",
    note="시간은 첫 번째 실행의 기록, 퍼블릭 서브넷의 적재는 실행하지 않은 구성, 2026-12-05, 오리건 리전(us-west-2)",
    out="인터넷",
    region="오리건 리전 (us-west-2)",
    store=("모델 저장소", "CloudFormation 스택 1개"),
    igw=("인터넷 게이트웨이", "NAT 요금 없음"),
    natgw=("NAT 게이트웨이", "GB당 0.045 USD"),
    vpce=("S3 게이트웨이 엔드포인트", "적재와 복사 모두 NAT를 거치지 않음"),
    hf=dict(title="Hugging Face", chip=REPO, lines=["MXFP4, 파일 80개, 626 GB"]),
    again="노드가 시작될 때마다 받는 것",
    hub=dict(title="Docker Hub", chip=IMAGE, lines=["엔진 이미지 15.6 GB, 161.7초"]),
    gh=dict(title="GitHub Releases", lines=["s5cmd 2.3.0 바이너리"]),
    ecr=dict(title="Amazon ECR Public", lines=["초기화 컨테이너 이미지"]),
    s3=dict(title="S3 모델 버킷", chip=PREFIX,
            lines=["객체 80개, 626 GB", "공개 접근 차단, TLS만 허용", "미완료 업로드는 2일 뒤 정리"],
            value="한 달 약 14.40 USD"),
    iam=dict(title="IAM 역할 2개", lines=["쓰기: 적재 Job", "읽기: 서빙 Pod", "EKS Pod Identity로 연결"]),
    vpc=("VPC", "EKS 클러스터", "적재 노드는 퍼블릭 서브넷, GPU 노드는 프라이빗 서브넷"),
    job=dict(title="적재 Job", tag="퍼블릭 서브넷", right="한 번만",
             lines=["퍼블릭 IP가 있는 Spot 노드, GPU 없음", "받는 대로 S3에 올리고 해시 대조"]),
    karp=dict(title="Karpenter",
              lines=["NodePool: Spot만, B200 8장 노드 한 대", "EC2NodeClass: NVMe RAID0, 이미지 사전 pull"]),
    ds=dict(title="DaemonSet", lines=["EKS Pod Identity Agent", "NVIDIA 디바이스 플러그인"]),
    node_arrow="Spot 노드 생성, 준비 104초",
    node=("GPU 노드", "Spot", "프라이빗 서브넷", "B200 GPU 8장, NVMe 8개를 RAID0으로 묶은 30.4 TB"),
    pod=("Pod ergo", "서비스 계정에 S3 읽기 역할 연결, fetch가 끝나면 sglang 시작"),
    fetch=dict(title="초기화 컨테이너 fetch", lines=["s5cmd로 S3에서 NVMe로 복사", "626 GB, 초당 12.38 GB"],
               value="오픈웨이트 복사 50.6초"),
    sglang=dict(title="컨테이너 sglang", lines=["SGLang, TP8 EP8, 포트 8000", "NVMe의 오픈웨이트를 GPU에 적재"],
                value="엔진 시작 353초"),
    nvme=("NVMe 볼륨 (hostPath)", "노드가 사라지면 오픈웨이트도 함께 사라짐"),
    wr=("쓰기", "읽기"),
    gpu=dict(title="B200 GPU 8장", lines=["GPU 한 장에 오픈웨이트 74.14 GB 적재", "텐서 병렬 8, 전문가 병렬 8"]),
    api=dict(title="OpenAI 호환 API", lines=["모델 이름은 Amazon-FMR/Ergo", "Pod 안에서 127.0.0.1:8000으로 요청", "Service는 만들지 않음"],
             value="적용부터 첫 응답까지 598초"),
    panels=[
        ("Spot 회수 뒤의 경로", [
            "회수 통지(2분 전)는 SQS 중단 큐를 거쳐 Karpenter로 전달",
            "새 노드는 2번부터 다시 진행, Hugging Face는 거치지 않음",
            "S3의 오픈웨이트와 IAM 역할은 남고 NVMe의 것과 받은 이미지는 사라짐",
            "회수는 일어나지 않아 새 노드에서 두 번째 실행으로 확인",
        ]),
        ("네트워크 경로와 요금", [
            "적재 노드는 퍼블릭 서브넷: 인터넷 게이트웨이로 받아 NAT 요금 없음",
            "첫 실행은 프라이빗 서브넷에서 NAT 경유: 약 650 GB, 약 28 USD(추정)",
            "GPU 노드는 시작될 때마다 약 17.7 GB를 NAT로 받음, 약 0.8 USD",
            "S3 전송은 두 서브넷 모두 게이트웨이 엔드포인트를 지나 요금 없음",
        ]),
        ("비용과 사고를 막는 장치", [
            "NodePool 한도는 GPU 8장(노드 한 대), 110분 뒤 만료",
            "단일 Pod여서 회수와 만료 뒤에 새 노드를 만들지 않음",
            "여유 공간이 700 GB 미만이면 복사를 중단해 루트 볼륨 보호",
            "서빙 Pod는 S3 읽기 전용 역할만 받고 버킷은 TLS 요청만 허용",
        ]),
    ],
)

T_EN = dict(
    title="Method B in detail: from loading the weights to an API response",
    sub_en="Sync once, then every new node reads from S3",
    sub_ko="Gray arrows: the one-time sync. Orange arrows: the path every new node repeats",
    note="Times are from the first run; the sync from a public subnet was not run. 2026-12-05, Oregon Region (us-west-2)",
    out="Internet",
    region="Oregon Region (us-west-2)",
    store=("Model store", "One CloudFormation stack"),
    igw=("Internet gateway", "No NAT charge"),
    natgw=("NAT gateway", "0.045 USD per GB"),
    vpce=("S3 gateway endpoint", "Sync and copy both stay off the NAT gateway"),
    hf=dict(title="Hugging Face", chip=REPO, lines=["MXFP4, 80 files, 626 GB"]),
    again="Fetched by every new node",
    hub=dict(title="Docker Hub", chip=IMAGE, lines=["Image 15.6 GB, 161.7 s"]),
    gh=dict(title="GitHub Releases", lines=["s5cmd 2.3.0 binary"]),
    ecr=dict(title="Amazon ECR Public", lines=["Init container image"]),
    s3=dict(title="S3 model bucket", chip=PREFIX,
            lines=["80 objects, 626 GB", "No public access, TLS only", "Stale uploads end in 2 days"],
            value="About 14.40 USD a month"),
    iam=dict(title="2 IAM roles", lines=["Write: sync Job", "Read: serving Pod", "Bound by EKS Pod Identity"]),
    vpc=("VPC", "EKS cluster", "Sync node in a public subnet, GPU node in a private subnet"),
    job=dict(title="Sync Job", tag="Public subnet", right="Once",
             lines=["Spot node with a public IP, no GPU", "Streams to S3, checks hashes"]),
    karp=dict(title="Karpenter",
              lines=["NodePool: Spot only, one 8-GPU B200 node", "EC2NodeClass: NVMe RAID0, image pre-pull"]),
    ds=dict(title="DaemonSets", lines=["EKS Pod Identity Agent", "NVIDIA device plugin"]),
    node_arrow="Spot node created, ready in 104 s",
    node=("GPU node", "Spot", "Private subnet", "8 B200 GPUs, 8 NVMe disks in RAID0 (30.4 TB)"),
    pod=("Pod ergo", "S3 read role on its service account; sglang starts after fetch"),
    fetch=dict(title="Init container fetch", lines=["s5cmd copies S3 to NVMe", "626 GB at 12.38 GB/s"],
               value="Weight copy 50.6 s"),
    sglang=dict(title="Container sglang", lines=["SGLang, TP8 EP8, port 8000", "Loads weights from NVMe to GPUs"],
                value="Engine start 353 s"),
    nvme=("NVMe volume (hostPath)", "The weights are lost when the node goes away"),
    wr=("write", "read"),
    gpu=dict(title="8 B200 GPUs", lines=["74.14 GB of weights loaded per GPU", "Tensor parallel 8, expert parallel 8"]),
    api=dict(title="OpenAI-compatible API", lines=["Served as Amazon-FMR/Ergo", "Requests inside the Pod to 127.0.0.1:8000", "No Service created"],
             value="598 s from apply to first response"),
    panels=[
        ("Path after a Spot interruption", [
            "A 2-minute notice reaches Karpenter through an SQS queue",
            "A new node repeats from step 2, without Hugging Face",
            "Stays: S3 weights, IAM roles. Lost: NVMe weights, images",
            "No interruption occurred; checked with a second run",
        ]),
        ("Network paths and charges", [
            "Sync node in a public subnet: internet gateway, no NAT charge",
            "First run: private subnet via NAT, 650 GB, an estimated 28 USD",
            "Each new GPU node pulls about 17.7 GB via NAT, about 0.8 USD",
            "S3 traffic uses the gateway endpoint in both subnets, no charge",
        ]),
        ("Guards against cost and accidents", [
            "NodePool limit: 8 GPUs (one node), expiry after 110 min",
            "A single Pod: no new node after interruption or expiry",
            "The copy stops below 700 GB free, protecting the root disk",
            "Read-only S3 role for the Pod; the bucket allows TLS only",
        ]),
    ],
)

T = T_EN if LANG == "en" else T_KO

ONCE = "slate"      # the one-time sync
EACH = "orange"     # repeated for every new node


def new_page(theme):
    """The canvas with the title, the two subtitle lines and the note. Sizes are for a figure shown 1280 px wide."""
    d = Doc(1920, 1080, theme)
    d.rect(0, 0, 1920, 1080, fill="bg")
    header(d, X0, 78, T["title"], T["sub_en"], T["sub_ko"], tsize=46, ssize=23, kosize=20)
    footer_note(d, X1, 1066, T["note"], size=18)
    return d


def code_chip(d, x, y, s, size=17, h=32, pad=11, box=None):
    """A resource name or a parameter in the code font inside a small box. Returns its width."""
    w = cw(s, size) + 2 * pad
    d.rect(x, y, w, h, rx=8, fill="panel", stroke="chipline", sw=1.1)
    d.text(x + pad, y + h / 2 + size * 0.35, s, size, 400, "text", box=box, family=CODE_FAMILY)
    return w


def lines_of(text, size, w, weight=400):
    """Wrap text to width w; a "|" in the text forces a break there."""
    out = []
    for part in text.split("|"):
        out += wrap_balanced(part, size, weight, w) if rw(part, size, weight) > w else [part]
    return out


def comp(d, x, y, w, h, s, icon=None, num=None, color=None, isz=38, tsize=20, ssize=17, tag_icon=None):
    """A component card: icon and title on the first row, then a code chip, wrapped lines and a measured value.

    s["tag"] is a neutral mark after the title (the subnet), with the official group icon tag_icon before it.
    """
    box = (x, y, w, h)
    d.rect(x, y, w, h, rx=12, fill=(color + "F") if color else "panel", fo=0.08 if color else None,
           stroke=color or "line2", sw=1.5 if color else 1.3)
    tx = x + 16
    if icon:
        d.icon(icon, x + 14, y + 12, isz)
        tx = x + 14 + isz + 12
    ty = y + 12 + isz / 2 + tsize * 0.36
    d.text(tx, ty, s["title"], tsize, 700, "text", box=box)
    if s.get("tag"):
        subnet_mark(d, tx + rw(s["title"], tsize, 700) + 12, y + 12 + isz / 2, s["tag"], tag_icon, box=box)
    if s.get("right"):
        d.text(x + w - 16, ty, s["right"], ssize, 700, EACH if color else ONCE, "end", box=box)
    cy = y + 12 + isz + 8
    if s.get("chip"):
        code_chip(d, x + 16, cy, s["chip"], 16, h=30, pad=9, box=box)
        cy += 38
    for entry in s.get("lines", ()):
        for ln in lines_of(entry, ssize, w - 32):
            d.text(x + 16, cy + ssize, ln, ssize, 400, "text2", box=box)
            cy += 24
    if s.get("value"):
        d.text(x + 16, cy + ssize + 2, s["value"], ssize, 700, "yellow" if color == "yellow" else EACH, box=box)
    if num:
        badge(d, x + 3, y + 3, num, r=14, size=16)


def subnet_mark(d, x, mid, text, icon=None, size=15, h=24, box=None):
    """The subnet of a node: the AWS group icon and a neutral chip, centered on mid. Returns the width used."""
    x0 = x
    if icon:
        d.icon(icon, x, mid - 11, 22)
        x += 27
    x += tag(d, x, mid - h / 2, text, color="slate", size=size, h=h, pad=10, box=box)
    return x - x0


def gate(d, xr, mid, text, size=15, h=26, pad=11):
    """A network element as a chip on a path, right edge at xr. Returns its left edge."""
    w = rw(text, size, 700) + 2 * pad
    x, y = xr - w, mid - h / 2
    d.rect(x, y, w, h, rx=h / 2, fill="card")        # hides the path under the chip
    tag(d, x, y, text, color="slate", size=size, h=h, pad=pad)
    return x


def frame(d, x, y, w, h, color="slate", dashed=True, fo=0.05, sw=1.4):
    d.rect(x, y, w, h, rx=14, fill=color + "F", fo=fo, stroke=color, sw=sw, dash="8 6" if dashed else None)


def panel(d, x, y, w, h, title, items):
    box = (x, y, w, h)
    card(d, x, y, w, h)
    d.text(x + 22, y + 38, title, 22, 700, "text", box=box)
    dot_list(d, x + 24, y + 72, w - 46, items, size=17, lh=24, gap=9, color="text2", box=box)


def landscape(theme):
    d = new_page(theme)
    top, mb = 150, 828                     # the map
    # ---- zones: the internet, the Region, the EKS cluster
    frame(d, X0, top, 288, mb - top, "slate", True, 0.04)
    d.text(X0 + 16, top + 32, T["out"], 19, 700, "muted")
    rx0 = X0 + 288 + 20
    card(d, rx0, top, X1 - rx0, mb - top)
    d.icon(REGION, rx0 + 14, top + 10, 28)
    d.text(rx0 + 50, top + 31, T["region"], 19, 700, "text")
    ex, ey, ew = 684, 166, 1174
    eh = mb - 14 - ey
    frame(d, ex, ey, ew, eh, "slate", True, 0.05)
    hx = ex + 14
    d.icon(VPC, hx, ey + 8, 30)
    d.text(hx + 38, ey + 30, T["vpc"][0], 20, 700, "text")
    hx += 38 + rw(T["vpc"][0], 20, 700) + 20
    d.icon(EKS, hx, ey + 8, 30)
    d.text(hx + 38, ey + 30, T["vpc"][1], 20, 700, "text")
    d.text(hx + 38 + rw(T["vpc"][1], 20, 700) + 14, ey + 30, T["vpc"][2], 16, 400, "muted")

    # ---- the internet: the source of the weights, and what every new node fetches
    c1, c1w = X0 + 14, 260
    comp(d, c1, 206, c1w, 140, T["hf"], icon=NET)
    d.text(c1, 474, T["again"], 17, 700, "muted")
    comp(d, c1, 494, c1w, 140, T["hub"], icon=POD, num=3)
    comp(d, c1, 648, c1w, 76, T["gh"], isz=20, tsize=18)
    comp(d, c1, 738, c1w, 76, T["ecr"], isz=20, tsize=18)

    # ---- the model store
    c2, c2w = rx0 + 20, 268
    d.icon(CFN, c2, 198, 34)
    d.text(c2 + 46, 216, T["store"][0], 20, 700, "text")
    d.text(c2 + 46, 240, T["store"][1], 16, 400, "muted")
    comp(d, c2, 300, c2w, 240, T["s3"], icon=S3, color="yellow", isz=44)
    comp(d, c2, 668, c2w, 146, T["iam"], icon=IAM)

    # ---- the EKS cluster: the Job and what was already there
    sx = ex + 18
    jw, kw = 380, 410
    comp(d, sx, 222, jw, 120, T["job"], icon=POD, num=1, tag_icon=PUB)
    comp(d, sx + jw + 16, 222, kw, 120, T["karp"], icon=SPOT)
    comp(d, sx + jw + kw + 32, 222, 1142 - jw - kw - 32, 120, T["ds"], icon=GEAR)

    # ---- the GPU node
    nx, ny, nw = sx, 404, 1142
    nh = mb - 28 - ny
    d.rect(nx, ny, nw, nh, rx=14, fill="orangeF", fo=0.05, stroke="orange", sw=1.6)
    badge(d, nx + 3, ny + 3, 2, r=14, size=16)
    d.icon(EC2, nx + 22, ny + 10, 30)
    hx = nx + 62
    d.text(hx, ny + 32, T["node"][0], 20, 700, "text")
    hx += rw(T["node"][0], 20, 700) + 12
    hx += code_chip(d, hx, ny + 10, INSTANCE, 16, h=30, pad=9) + 10
    hx += tag(d, hx, ny + 12, T["node"][1], color="orange", size=16, h=26, pad=12) + 12
    hx += subnet_mark(d, hx, ny + 25, T["node"][2], PRIV, size=16, h=26) + 14
    d.text(hx, ny + 31, T["node"][3], 17, 400, "text2")
    # the Pod: the init container, then the engine
    px, py, pw, ph = nx + 16, 458, 664, 202
    frame(d, px, py, pw, ph, "slate", True, 0.06)
    d.icon(POD, px + 12, py + 7, 26)
    d.text(px + 46, py + 27, T["pod"][0], 18, 700, "text")
    d.text(px + 46 + rw(T["pod"][0], 18, 700) + 12, py + 27, T["pod"][1], 16, 400, "muted")
    fx, fw_ = px + 14, 312
    gx, gw_ = fx + fw_ + 14, 310
    cy, ch = 500, 146
    comp(d, fx, cy, fw_, ch, T["fetch"], num=4, isz=20)
    comp(d, gx, cy, gw_, ch, T["sglang"], num=5, isz=20)
    # the NVMe volume under the Pod
    vy = 700
    vh = ny + nh - 14 - vy
    d.rect(px, vy, pw, vh, rx=12, fill="yellowF", fo=0.08, stroke="yellow", sw=1.5)
    d.icon(DISK, px + 14, vy + 25, 36)
    d.text(px + 62, vy + 34, T["nvme"][0], 19, 700, "text")
    code_chip(d, px + 62 + rw(T["nvme"][0], 19, 700) + 12, vy + 12, HOSTPATH, 16, h=30, pad=9)
    d.text(px + 62, vy + 64, T["nvme"][1], 17, 400, "text2")
    wx, rdx = fx + fw_ / 2, gx + gw_ / 2
    d.arrow([(wx, cy + ch), (wx, vy - 4)], color=EACH, sw=2.2)
    d.arrow([(rdx, vy), (rdx, cy + ch + 4)], color=EACH, sw=2.2)
    d.text(wx + 12, 686, T["wr"][0], 15, 700, "muted")
    d.text(rdx + 12, 686, T["wr"][1], 15, 700, "muted")
    # the GPUs and the API
    qx = px + pw + 22
    qw = nx + nw - 14 - qx
    comp(d, qx, py, qw, 124, T["gpu"], icon=GPU)
    ay = py + 124 + 22
    comp(d, qx, ay, qw, vy + vh - ay, T["api"], icon=API, num=6)
    d.arrow([(gx + gw_, 530), (qx - 4, 530)], color=EACH, sw=2.2)
    d.arrow([(gx + gw_, ay + 22), (qx - 4, ay + 22)], color=EACH, sw=2.2)

    # ---- the paths
    # the S3 gateway endpoint on the edge of the VPC: both S3 paths cross it
    d.rect(ex - 6, 318, 12, 216, rx=6, fill="slateF", fo=0.55, stroke="slate", sw=1.2)
    d.line(ex + 6, 373, sx, 373, stroke="slate", sw=1.4)
    vw = tag(d, sx, 360, T["vpce"][0], color="slate", size=15, h=26, pad=11)
    d.text(sx + vw + 10, 378.5, T["vpce"][1], 16, 400, "muted")
    # 1: Hugging Face -> the internet gateway -> the Job in the public subnet -> the endpoint -> S3, once
    d.arrow([(c1 + c1w, 280), (sx - 4, 280)], color=ONCE, sw=2.2)
    d.arrow([(sx, 332), (c2 + c2w + 4, 332)], color=ONCE, sw=2.2)
    g0 = gate(d, ex - 12, 280, T["igw"][0])
    d.text(g0 - 10, 271, T["igw"][1], 16, 700, "text", "end")
    # 2: Karpenter creates the node
    kx = sx + jw + 16 + kw / 2
    d.arrow([(kx, 342), (kx, ny - 4)], color=EACH, sw=2.2)
    d.text(kx + 14, 381, T["node_arrow"], 17, 700, "text")
    # 3: the images and the copy tool through the NAT gateway, for every new node
    ly, jx = 604, X0 + 288 + 10
    d.arrow([(c1 + c1w, ly), (nx - 4, ly)], color=EACH, sw=2.2)
    d.arrow([(c1 + c1w, 776), (jx, 776), (jx, ly)], color=EACH, sw=2.2, head=False)
    d.arrow([(c1 + c1w, 686), (jx, 686)], color=EACH, sw=2.2, head=False)
    g1 = gate(d, ex - 12, ly, T["natgw"][0])
    d.text(g1 - 10, ly - 9, T["natgw"][1], 16, 700, EACH, "end")
    # 4: S3 -> the endpoint -> the init container
    d.arrow([(c2 + c2w, 520), (fx - 4, 520)], color=EACH, sw=2.2)

    # ---- the three panels
    y2, g = mb + 16, 16
    w3 = (W - 2 * g) / 3
    for i, (title, items) in enumerate(T["panels"]):
        panel(d, X0 + i * (w3 + g), y2, w3, 1044 - y2, title, items)
    return d.svg()
