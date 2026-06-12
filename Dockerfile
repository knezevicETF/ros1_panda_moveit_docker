# Start with an official ROS  base image for the desired distribution
FROM osrf/ros:noetic-desktop-full

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    ROS_DISTRO=noetic

ARG USERNAME=user
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
    && apt-get update \
    && apt-get install -y sudo \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}
    
# Install essential packages and ROS development tools
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        bash-completion \
        curl \
        gdb \
        git \
        micro \
        openssh-client \
        sudo \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Setup user configuration
#RUN groupadd --gid $USER_GID $USERNAME \
#    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
#    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers \
#    && echo "source /opt/ros/$ROS_DISTRO/setup.bash" >> /home/$USERNAME/.bashrc \
#    && echo "source /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash" >> /home/$USERNAME/.bashrc
    
USER $USERNAME

# Install some ROS dependencies to create a cache layer
RUN sudo apt-get update \
    && sudo apt-get install -y --no-install-recommends \
    ros-noetic-gazebo-ros-pkgs \
    ros-noetic-gazebo-ros-control \
    ros-noetic-ros-control \
    ros-noetic-ros-controllers \
    ros-noetic-controller-manager \
    ros-noetic-controller-manager-msgs \
    ros-noetic-control-msgs \
    ros-noetic-realtime-tools \
    ros-noetic-joint-state-controller \
    ros-noetic-joint-trajectory-controller \
    ros-noetic-joint-state-publisher \
    ros-noetic-joint-state-publisher-gui \
    ros-noetic-robot-state-publisher \
    ros-noetic-moveit \
    ros-noetic-moveit-ros-move-group \
    ros-noetic-moveit-kinematics \
    ros-noetic-moveit-planners-ompl \
    ros-noetic-moveit-ros-visualization \
    ros-noetic-moveit-simple-controller-manager \
    ros-noetic-rviz \
    ros-noetic-xacro \
    libxcb-xinerama0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render-util0 \
    libxcb-shape0 \
    libxcb-shm0 \
    libxcb-sync1 \
    libxcb-xfixes0 \
    libxkbcommon-x11-0 \
    libglu1-mesa \
    ros-noetic-catkin \
    ros-noetic-libfranka \
    && sudo apt-get clean \
    && sudo rm -rf /var/lib/apt/lists/*

# Copy the welcome file
#COPY welcome.bashrc /tmp/welcome.bashrc

# Add welcome message to interactive shells
#RUN cat /tmp/welcome.bashrc >> /home/$USERNAME/.bashrc

WORKDIR /catkin_ws

# Install ROS 1 dependencies and prepare catkin workspace
RUN mkdir -p src
#COPY archive.repos src/
RUN sudo chown -R $USERNAME:$USERNAME /catkin_ws \
    #&& vcs import src < src/archive.repos --recursive --skip-existing \
    && sudo apt-get update \
    && rosdep update \
    && rosdep install --from-paths src --ignore-src --rosdistro $ROS_DISTRO -y \
    && sudo apt-get clean \
    && sudo rm -rf /var/lib/apt/lists/* \
    && rm -rf /home/$USERNAME/.ros \
    && rm -rf src \
    && mkdir -p src
USER root

COPY ./entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER $USERNAME

# Set the default shell to bash and the workdir to the source directory
SHELL [ "/bin/bash", "-c" ]
ENTRYPOINT [ "/entrypoint.sh" ]
CMD [ "/bin/bash" ]
WORKDIR /catkin_ws