cmake_minimum_required(VERSION 3.21)

project(cungus VERSION 0.1 LANGUAGES CXX CUDA)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_CUDA_USE_RESPONSE_FILE_FOR_INCLUDES OFF)

if(PROJECT_SOURCE_DIR STREQUAL PROJECT_BINARY_DIR)
  message(
    FATAL_ERROR
      "In-source builds not allowed. Please make a new directory (called a build directory) and run CMake from there."
  )
endif()

set(headers
  include/cungus/math.h
  include/cungus/img.h
)

set(sources
  src/math.cu
  src/img.cu
)

add_library(${PROJECT_NAME} ${headers} ${sources})
add_library(${PROJECT_NAME}::${PROJECT_NAME} ALIAS ${PROJECT_NAME})
target_compile_features(${PROJECT_NAME} PUBLIC cxx_std_17)
target_compile_options(${PROJECT_NAME} PUBLIC
  "$<$<COMPILE_LANG_AND_ID:CXX,MSVC>:/permissive->"
)

configure_file(
  cmake/version.hpp.in
  "${PROJECT_BINARY_DIR}/include/${PROJECT_NAME}/version.hpp"
  @ONLY
)

target_include_directories(${PROJECT_NAME} PUBLIC
  "$<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>"
  "$<BUILD_INTERFACE:${PROJECT_BINARY_DIR}/include>"
)

include(cmake/install.cmake)

option(CUNGUS_BUILD_EXAMPLES "Build cungus examples" ${PROJECT_IS_TOP_LEVEL})
if(CUNGUS_BUILD_EXAMPLES)
  add_subdirectory(examples)
endif()
