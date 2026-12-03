#pragma once

#include <vector>
#include <stdint.h>

static_assert(sizeof(Point) == 32);
static_assert(alignof(Point) == 8);

static_assert(offsetof(Point, x) == 0);
static_assert(offsetof(Point, y) == 8);
static_assert(offsetof(Point, z) == 16);
static_assert(offsetof(Point, active) == 24);

struct Point {
    double x;
    double y;
    double z;
    int32_t f;
};

void init_haskell(int argc, char** argv);
void free_haskell();
std::vector<Point> get_map(const char* rcsb_id, int top);
