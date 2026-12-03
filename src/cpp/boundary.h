#pragma once

#include <vector>
#include <stdint.h>

struct Point {
    double x;
    double y;
    double z;
    int32_t f;
};

void init_haskell(int argc, char** argv);
void free_haskell();
std::vector<Point> get_map(const char* rcsb_id, int top);
