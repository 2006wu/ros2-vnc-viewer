export TERM=xterm-256color

if [ -f /opt/ros/humble/setup.bash ]; then
  . /opt/ros/humble/setup.bash
fi

workspace="$HOME/Eurobot-2026-Navigation-ws"
if [ -f "$workspace/install/setup.bash" ]; then
  . "$workspace/install/setup.bash"
elif [ -f "$workspace/Eurobot-2026-Navigation2/install/setup.bash" ]; then
  . "$workspace/Eurobot-2026-Navigation2/install/setup.bash"
fi
unset workspace

PS1='\[\e[01;32m\]\u@\h\[\e[00m\]:\[\e[01;34m\]\w\[\e[00m\]\$ '

alias sim='ros2 launch navigation2_run sim_launch.py'
alias object='ros2 run object_layer ObjectSim'
alias rival='ros2 run object_layer ObjectSim'
