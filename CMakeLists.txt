cmake_minimum_required(VERSION 3.16)
project(vulkan-demo LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Vulkan REQUIRED)
find_package(glfw3 REQUIRED)

add_executable(vulkan-demo main.cpp glfw_guard.h)

get_filename_component(SLANGC_SDK_BIN "${Vulkan_INCLUDE_DIR}/../bin" ABSOLUTE)
file(GLOB SLANGC_FALLBACK_BINS "$ENV{HOME}/vulkansdk/*/x86_64/bin")

find_program(SLANGC_EXECUTABLE slangc
    HINTS "$ENV{VULKAN_SDK}/bin" ${SLANGC_SDK_BIN}
    PATHS ${SLANGC_FALLBACK_BINS}
    REQUIRED)

function(add_slang_shader_target TARGET)
  cmake_parse_arguments("SHADER" "" "" "SOURCES" ${ARGN})
  if(NOT SHADER_SOURCES)
    message(FATAL_ERROR "add_slang_shader_target(${TARGET}) needs SOURCES")
  endif()
  set(SHADERS_DIR ${CMAKE_CURRENT_SOURCE_DIR}/shaders)
  file(MAKE_DIRECTORY ${SHADERS_DIR})
  add_custom_command(
      OUTPUT ${SHADERS_DIR}/slang.spv
      COMMAND ${SLANGC_EXECUTABLE} ${SHADER_SOURCES} -target spirv -profile spirv_1_4
              -emit-spirv-directly -fvk-use-entrypoint-name
              -entry vertMain -entry fragMain -o slang.spv
      WORKING_DIRECTORY ${SHADERS_DIR}
      DEPENDS ${SHADER_SOURCES}
      COMMENT "Compiling Slang shaders"
      VERBATIM)
  add_custom_target(vulkan-shaders DEPENDS ${SHADERS_DIR}/slang.spv)
endfunction()

add_slang_shader_target(vulkan-shaders
    SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/shaders/shader.slang)
add_dependencies(vulkan-demo vulkan-shaders)

target_compile_definitions(vulkan-demo PRIVATE VULKAN_HPP_NO_STRUCT_CONSTRUCTORS)

target_link_libraries(vulkan-demo PRIVATE Vulkan::Vulkan glfw)


