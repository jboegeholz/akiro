from setuptools import find_packages, setup
import os
from glob import glob

package_name = 'ball_tracker'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['tests']),
    data_files=[
        (os.path.join('share', package_name, 'config'), glob('config/*.yaml')),
        (os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
        (os.path.join('share', package_name, 'urdf'), glob('urdf/*.urdf')),
        (os.path.join('share', package_name, 'meshes'), glob('meshes/*.stl')),  # symlink to 3d_models/stl
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
        ('lib/' + package_name, [package_name + '/blob_detector.py']), # to avoid importing module via package name# to avoid importing module via package name
        ('lib/' + package_name, [package_name + '/openrb_drive_bot.py']), # to avoid importing module via package name
    ],
    install_requires=['setuptools', 'dynamixel-sdk'],
    zip_safe=True,
    maintainer='jboegeholz',
    maintainer_email='jboegeholz@todo.todo',
    description='TODO: Package description',
    license='TODO: License declaration',
    entry_points={
        'console_scripts': [
            'process_image = ball_tracker.process_image:main',
            'follow_ball = ball_tracker.follow_ball:main',
            'openrb_drive_bot = ball_tracker.openrb_drive_bot:main'
        ],
    },
)
