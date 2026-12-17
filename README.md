<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:16A34A,45:2563EB,100:6D28D9&height=190&section=header&text=AWS%20VPC%20Networking&fontSize=42&fontColor=ffffff&animation=fadeIn" alt="AWS VPC Networking Banner" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/AWS-VPC-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white" alt="AWS VPC" />
  <img src="https://img.shields.io/badge/Subnets-2%20Public%20%2B%202%20Private-2563EB?style=for-the-badge" alt="Subnets" />
  <img src="https://img.shields.io/badge/Route%20Tables-Public%20%2F%20Private-16A34A?style=for-the-badge" alt="Route Tables" />
  <img src="https://img.shields.io/badge/NAT%20Gateway-Private%20Outbound-6D28D9?style=for-the-badge" alt="NAT Gateway" />
</p>

# Project 02 (AWS): VPC Complete Networking + EC2 Deployment

Welcome to the VPC hands-on project. In this project, you will create your own AWS network with public/private subnets, route tables, Internet Gateway, NAT Gateway, and an EC2 server running inside your custom VPC.

> Goal: Understand the real traffic flow: **VPC → subnets → route tables → IGW/NAT → EC2 deployment**.

---

## Project Snapshot

| Area | Details |
|---|---|
| Cloud | AWS |
| Service | VPC + EC2 |
| Network | 2 Public subnets + 2 Private subnets |
| Internet Access | IGW for public, NAT Gateway for private outbound |
| App Server | Ubuntu EC2 in public subnet |
| Final Output | Web app running inside your own custom VPC |

## Agenda (What we will build)
1. Build a **VPC** with:
   - **Internet Gateway (IGW)**
   - **2 Public subnets** + **Public Route Table**
   - **2 Private subnets** + **Private Route Table**
   - **NAT Gateway** for private outbound internet access
2. Launch an **EC2** instance inside the **Public subnet of our custom VPC**.
3. Deploy a simple web page (DevOps workflow) by running:
   - `./deploy-ec2-apache.sh`
4. Verify:
   - Browser can access via **EC2 Public IP**
   - Private subnet has **no public inbound**, but can reach the internet outbound (via NAT)

---

## End of Project (What you achieve)
- You understand how traffic flows in a real VPC:
  - **Public subnets**: inbound `HTTP/SSH` reaches EC2 through IGW route table
  - **Private subnets**: outbound internet uses NAT, but direct inbound is blocked
- You can deploy a real website on EC2 (Ubuntu + Apache2) and serve content from:
  - `/var/www/html`
- Final result: your server runs inside the network you created.

---

## Architecture

### 1) VPC Networking Flow (2 Public + 2 Private Subnets)

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#efe7ff", "primaryBorderColor": "#6d28d9", "lineColor": "#2563eb", "fontFamily": "Inter, Arial", "tertiaryColor": "#dcfce7"}}}%%
flowchart LR
  %% Styling (GitHub Mermaid)
  classDef vpc fill:#efe7ff,stroke:#6d28d9,stroke-width:2px,color:#111827;
  classDef pub fill:#dbeafe,stroke:#2563eb,stroke-width:2px,color:#0f172a;
  classDef priv fill:#dcfce7,stroke:#16a34a,stroke-width:2px,color:#0f172a;
  classDef gw fill:#fff7ed,stroke:#f59e0b,stroke-width:2px,color:#0f172a;
  classDef rt fill:#f1f5f9,stroke:#94a3b8,stroke-width:2px,color:#0f172a;
  classDef user fill:#ffffff,stroke:#111827,stroke-width:1.5px,color:#111827;

  User["User / Browser"]

  subgraph VPC["VPC CIDR"]
    direction TB
    IGW["Internet Gateway IGW"]
    NAT["NAT Gateway in Public Subnet"]

    subgraph PUB[Public Subnets]
      direction TB
      PUB1[Public Subnet 1]
      PUB2[Public Subnet 2]
      EC2[EC2 Public Instance]
      RT_PUB[Public Route Table]
    end

    subgraph PRIV[Private Subnets]
      direction TB
      PRIV1[Private Subnet 1]
      PRIV2[Private Subnet 2]
      APP["Private App DB - no public inbound"]
      RT_PRIV[Private Route Table]
    end
  end

  User -->|HTTP/SSH inbound| RT_PUB
  RT_PUB -->|Route: 0.0.0.0/0 -> IGW| IGW
  IGW -->|Internet access| User

  PUB1 --- RT_PUB
  PUB2 --- RT_PUB
  PRIV1 --- RT_PRIV
  PRIV2 --- RT_PRIV

  %% Public subnet: outbound uses Public route table -> IGW
  EC2 -->|Outbound| RT_PUB

  %% Private subnet: outbound uses Private route table -> NAT
  APP -->|Outbound| RT_PRIV
  RT_PRIV -->|Route: 0.0.0.0/0 -> NAT| NAT
  NAT -->|Outbound to Internet| User

  %% Classes
  class VPC vpc
  class PUB pub
  class PRIV priv
  class IGW,NAT gw
  class RT_PUB,RT_PRIV rt
```

### 2) EC2 Deployment Flow (DevOps engineer installs Apache + deploys app)

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#e0f2fe", "primaryBorderColor": "#0284c7", "lineColor": "#16a34a", "fontFamily": "Inter, Arial", "tertiaryColor": "#fef3c7"}}}%%
flowchart TD
  User["Student User"]
  Conn1["Connect to EC2 - MobaXterm or Console Connect"]
  DevOps["DevOps Engineer"]
  Install["Install Apache2 - apt-get and systemctl"]
  Clone["Clone repo and copy web files"]
  Serve["Apache serves from /var/www/html"]
  Browser["Browser sees the web page"]

  User --> Conn1 --> DevOps
  DevOps --> Install --> Clone --> Serve --> Browser

  style Conn1 fill:#e0f2fe,stroke:#0284c7,stroke-width:1.5px
  style Install fill:#dcfce7,stroke:#16a34a,stroke-width:1.5px
  style Clone fill:#fef3c7,stroke:#f59e0b,stroke-width:1.5px
  style Serve fill:#efe7ff,stroke:#6d28d9,stroke-width:1.5px
```

---

## SECTION 1: Create VPC (Networking)

### Step 1.1 Create VPC
1. AWS Console → search **VPC** → open **VPC service**
2. Go to **Your VPCs** → **Create VPC**
3. Create only VPC:
   - Name: `project02-vpc`
   - IPv4 CIDR: `10.0.0.0/16`

### Step 1.2 Create 2 Public and 2 Private Subnets
Create 4 subnets inside `project02-vpc`:

| Subnet name | CIDR | Type |
|---|---:|---|
| `public-subnet-1` | `10.0.1.0/24` | Public |
| `public-subnet-2` | `10.0.2.0/24` | Public |
| `private-subnet-1` | `10.0.3.0/24` | Private |
| `private-subnet-2` | `10.0.4.0/24` | Private |

Use different Availability Zones if possible.

### Step 1.3 Create Internet Gateway (IGW)
1. VPC → **Internet Gateways** → **Create internet gateway**
2. Name: `project02-igw`
3. Attach it to `project02-vpc`

### Step 1.4 Create 2 Route Tables
Create two route tables inside `project02-vpc`:

1. **Public Route Table**
   - Name: `public-rt`
   - Add route:
     - Destination: `0.0.0.0/0`
     - Target: `project02-igw`
   - Associate:
     - `public-subnet-1`
     - `public-subnet-2`

2. **Private Route Table**
   - Name: `private-rt`
   - Associate:
     - `private-subnet-1`
     - `private-subnet-2`

At this point:
- Public subnets are public because they use route `0.0.0.0/0 -> IGW`
- Private subnets are private because there is no direct IGW route

### Step 1.5 Create NAT Gateway (for private subnet outbound)
1. Allocate an **Elastic IP**
2. Create **NAT Gateway** in `public-subnet-1`
3. Go to `private-rt`
4. Add route:
   - Destination: `0.0.0.0/0`
   - Target: NAT Gateway

Now private subnets can access internet outbound, but public internet cannot directly enter private subnet.

---

## SECTION 2: Security Group (allow web access)

Create a Security Group for EC2 in Public subnet:
- Inbound:
  - `SSH (22)` → `My IP` (recommended)
  - `HTTP (80)` → `Anywhere` (for students to see the page)

---

## SECTION 3: Launch EC2 in Public subnet

1. EC2 → Launch Instance
2. Choose Ubuntu 22.04 LTS
3. Network settings:
   - VPC: `project02-vpc`
   - Subnet: `public-subnet-1`
   - Auto-assign Public IP: Enable
4. Attach the Security Group (allow 22/80)
5. Wait for instance status checks to pass

---

## SECTION 4: Deploy web page (run one script)

### Step 4.1 Connect to EC2
Use **Option A (MobaXterm)** or **Option B (Console Connect)**.

### Step 4.2 Clone this VPC repo and deploy
After you connect, run:
```bash
mkdir -p ec2appdeployment
cd ec2appdeployment

git clone https://github.com/devopsmate7/End-End-VPC-project.git .
chmod +x ./deploy-ec2-apache.sh
./deploy-ec2-apache.sh
```

### Step 4.3 Verify
Open in browser:
- `http://<EC2_PUBLIC_IP>`

Final output: the application is running on an EC2 server inside the custom VPC network you created.

---

## Cleanup (avoid charges)
Terminate EC2 first, then delete:
- NAT Gateway
- Subnets
- Route tables
- VPC

