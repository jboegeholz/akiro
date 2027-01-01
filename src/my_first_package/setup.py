from setuptools import find_packages, setup
import os
from glob import glob

package_name = 'my_first_package'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['tests']),
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
        (os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
        (os.path.join('share', package_name, 'config'), glob('config/*.yaml')),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='jboegeholz',
    maintainer_email='joern.boegeholz@protonmail.com',
    description='Example package for learning ROS 2',
    license='MIT',
    entry_points={
        'console_scripts': [
            'talker = my_first_package.publisher:main',
            'listener = my_first_package.subscriber:main',
        ],
    },
)
