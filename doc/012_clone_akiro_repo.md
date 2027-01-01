## git installieren

    sudo apt-get install git 


## Dieses Repo klonen

    cd ~
    git clone https://github.com/jboegeholz/akiro.git      


## Repo bauen
    
    cd ~/akiro
    rosdep init
    rosdep install
    colcon build
    source install/setup.bash