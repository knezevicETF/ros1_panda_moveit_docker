# ROS 1 Noetic Development Container

A Docker-based development environment for ROS 1 Noetic projects, with support for Gazebo simulation, MoveIt motion planning, RViz visualization, and real-time robot control. Integrates with VS Code Dev Containers.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) with Docker Compose
- [VS Code](https://code.visualstudio.com/) + [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) (optional)
- An X11 server for GUI tools (RViz, Gazebo)
  - **Linux:** available natively
  - **Windows:** via [WSLg](https://github.com/microsoft/wslg) or an X server like VcXsrv
  - **macOS:** via [XQuartz](https://www.xquartz.org/)

## Project Structure

```
ros_1/
├── Dockerfile              # ROS Noetic image with Gazebo, MoveIt, and Franka support
├── docker-compose.yaml     # Container orchestration and volume/environment config
├── entrypoint.sh           # Sources ROS environment on container start
├── .devcontainer/
│   └── devcontainer.json   # VS Code Dev Container configuration
└── .catkin_ws/             # Your ROS packages (mounted into the container)
```

## Included ROS Packages

| Category | Packages |
|---|---|
| Simulation | `gazebo-ros-pkgs`, `gazebo-ros-control` |
| Control | `ros-control`, `ros-controllers`, `controller-manager`, `realtime-tools` |
| Motion planning | `moveit`, `moveit-kinematics`, `moveit-planners-ompl` |
| Visualization | `rviz`, `joint-state-publisher-gui` |
| Robot description | `xacro`, `robot-state-publisher` |
| Hardware | `libfranka` (Franka Emika Panda) |

## Getting Started

### 1. Clone your ROS packages

Place your ROS packages inside `.catkin_ws/` in the project root. This directory is mounted into the container at `/catkin_ws/src`.

```bash
mkdir -p .catkin_ws
cd .catkin_ws
git clone <your-ros-package>
```

### 2. Set the X11 path (for GUI tools)

Export the `X11_PATH` environment variable pointing to your X11 socket directory before starting the container:

```bash
# Linux
export X11_PATH=/tmp/.X11-unix

# Allow X connections from Docker (Linux)
xhost +local:docker
```

On Windows with WSLg, the X11 socket is handled automatically.

### 3. Start the container

**Option A — VS Code Dev Containers (recommended):**

Open the project folder in VS Code and select **"Reopen in Container"** when prompted. VS Code will build the image and connect directly to `/catkin_ws/src`.

**Option B — Docker Compose directly:**

```bash
docker compose up --build -d
docker compose exec archive_ros1 bash
```

### 4. Build your workspace

Inside the container:

```bash
cd /catkin_ws
catkin_make
source devel/setup.bash
```

## Real-Time Configuration

The container is configured for real-time robot control:

- `SYS_NICE` capability — allows setting real-time thread priorities
- `ulimits rtprio: 99` — maximum real-time scheduling priority
- `privileged: true` — required for hardware device access via `/dev`
- `limits.conf` — bind-mounted from the project root for system-level resource limits

You must provide a `limits.conf` file in the project root. Minimal example:

```
@realtime - rtprio 99
@realtime - memlock unlimited
```

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `DISPLAY` | `:0` | X11 display for GUI applications |
| `QT_X11_NO_MITSHM` | `1` | Required for Qt apps in Docker |
| `ROS_MASTER_URI` | `http://localhost:11311` | ROS Master address |
| `ROS_HOSTNAME` | `localhost` | This node's hostname for ROS networking |
| `X11_PATH` | *(must be set on host)* | Host path to X11 socket directory |

## WSLg Support

When running on Windows with WSLg, the container mounts `/run/desktop/mnt/host/wslg` for GPU-accelerated GUI rendering. To enable Wayland and audio, uncomment the relevant environment variables in `docker-compose.yaml`:

```yaml
WAYLAND_DISPLAY: wayland-0
XDG_RUNTIME_DIR: /mnt/wslg/runtime-dir
PULSE_SERVER: /mnt/wslg/PulseServer
```

## Notes

- ROS Noetic is the final ROS 1 distribution (EOL May 2025). For new projects, consider [ROS 2](https://docs.ros.org/en/rolling/).
- The container image is built for `linux/amd64`. On Apple Silicon Macs, Docker will use Rosetta emulation (slower build times are expected).
- Port `10000` is forwarded to the host for any web-based tools or ROS bridges you may run.
