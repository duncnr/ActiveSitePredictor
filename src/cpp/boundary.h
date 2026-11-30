#ifndef BOUNDARY_H
#define BOUNDARY_H

#include <string>
#include <vector>

struct Point {
    double x;
    double y;
    double z;
};

void initialize_haskell(int argc, char** argv);

void shutdown_haskell();

std::vector<Point> get_map(const char* rcsb_id);

#endif
