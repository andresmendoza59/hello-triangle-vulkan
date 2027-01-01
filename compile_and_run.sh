#!/bin/bash
set -e

cmake -S . -B build/
cmake --build build/ -j

VK_ADD_LAYER_PATH=/home/andres/vulkansdk/1.4.370.0/x86_64/share/vulkan/explicit_layer.d ./build/vulkan-demo
