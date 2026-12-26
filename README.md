# ROS 2 VNC Viewer

Run RViz2 from a ROS 2 Humble container and open its terminal with a VNC client on macOS. The Compose service uses a Linux amd64 image, which Docker Desktop runs through emulation on Apple Silicon.

## Quick start

From the repository root, set an existing workspace directory and a VNC password of at least six characters:

```bash
export ROS2_WORKSPACE="$HOME/Eurobot-2026-Navigation-ws"
export VNC_PASSWORD='change-me'
docker compose -f docker/docker-compose.yaml up -d --build
```

Connect a VNC client to `127.0.0.1:5901` and open a terminal in the XFCE desktop and run `rviz2`. The workspace is mounted at `~/Eurobot-2026-Navigation-ws` inside the container. A built workspace with `install/setup.bash` at that location or in its `Eurobot-2026-Navigation2` subdirectory is sourced automatically.

For Eurobot, use `sim` after building a workspace that provides `navigation2_run`, such as [Eurobot-2026-SIMA](https://github.com/2006wu/Eurobot-2026-SIMA). Start only the RViz2 viewer if the navigation stack is running elsewhere.

| Location | Purpose |
| --- | --- |
| [docker/Dockerfile](docker/Dockerfile) | ROS 2 Humble, RViz2, Nav2 and TigerVNC image. |
| [docker/docker-compose.yaml](docker/docker-compose.yaml) | Workspace mount, VNC port and container settings. |
| [docker/ros-workspace.bash](docker/ros-workspace.bash) | ROS setup and Eurobot commands for the VNC terminal. |
| [docker/start-vnc.sh](docker/start-vnc.sh) | Starts the VNC server and terminal session. |

Compose binds the VNC port to the host loopback by default. Set `VNC_BIND_ADDRESS` to choose a different interface. Stop the viewer with `docker compose -f docker/docker-compose.yaml down`.

## Groot2 in the VNC desktop
This image does not preinstall Groot2.
If you want to visualize Nav2 behavior trees with Groot2, install it inside the running VNC session as follows.

Note: The container is already running as linux/amd64.
Groot2 is x86_64 only, so this is required on Apple Silicon.

### Step 1: Open a terminal inside VNC
- Connect to localhost:5901 via VNC using the configured password.
- Use the terminal in the XFCE desktop.
- (Optional) verify architecture:
```
uname -m   # should print: x86_64
```

### Step 2: Download the Groot2 Linux installer and run the installer
In the VNC terminal:
```
cd ~
wget "https://s3.us-west-1.amazonaws.com/download.behaviortree.dev/groot2_linux_installer/Groot2-v1.6.1-linux-installer.run" \
    -O Groot2-installer.run

chmod +x Groot2-installer.run
```

```
./Groot2-installer.run
```

```
~/Groot2/bin/groot2
```
### Step 3: Launch Groot2
In VNC terminal:
```
~/Groot2/bin/groot2
```
(Optional) add a shell alias so you can just type groot2:
```
echo "alias groot2='$HOME/Groot2/bin/groot2'" >> ~/.bashrc
source ~/.bashrc
```
Now you can start Groot2 with:
```
groot2
```
then load the file from the project
Zoom in -> swipe left with two fingers
Zoom out -> swipe right with two fingers

## Smoke test

Run `./scripts/smoke-test.sh` with Docker Compose and Python 3. It builds the viewer, verifies the VNC protocol on a temporary loopback port, and checks that RViz2 initializes OpenGL. The temporary test container is removed when the check ends.
