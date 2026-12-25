cmake_minimum_required(VERSION 3.8)
project(akiro_description NONE)

find_package(ament_cmake REQUIRED)

install(DIRECTORY urdf config
  DESTINATION share/${PROJECT_NAME}
)

# meshes/ is a symlink to 3d_models/stl: install the files, not the link
file(GLOB MESH_FILES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/meshes/*.stl")
install(FILES ${MESH_FILES}
  DESTINATION share/${PROJECT_NAME}/meshes
)

ament_package()
