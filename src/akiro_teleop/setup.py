from setuptools import find_packages, setup
import os
from glob import glob

package_name = 'akiro_teleop'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['tests']),
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
        (os.path.join('share', package_name, 'config'), glob('config/*.yaml')),
        (os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
    ],
    install_requires=['setuptools', 'dynamixel-sdk'],
    zip_safe=True,
    maintainer='jboegeholz',
    maintainer_email='jboegeholz@todo.todo',
    description='Drive the AKIRO robot with a gamepad',
    license='TODO: License declaration',
    entry_points={
        'console_scripts': [
            'openrb_drive_bot = akiro_teleop.openrb_drive_bot:main'
        ],
    },
)
