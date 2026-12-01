#pragma once

#include <vector>

struct Point {
    double x;
    double y;
    double z;
};

void init_haskell(int argc, char** argv);
void free_haskell();
std::vector<Point> get_map(const char* rcsb_id);
