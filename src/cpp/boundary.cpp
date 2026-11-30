#include "boundary.h"

#include <HsFFI.h>
#include "ASPLib_stub.h"

#include <cstddef>
#include <memory>
#include <stdexcept>
#include <type_traits>

static_assert(std::is_standard_layout_v<Point>);
static_assert(sizeof(Point) == 3 * sizeof(double));
static_assert(alignof(Point) == alignof(double));
static_assert(offsetof(Point, x) == 0);
static_assert(offsetof(Point, y) == sizeof(double));
static_assert(offsetof(Point, z) == 2 * sizeof(double));

void initialize_haskell(int argc, char** argv) { hs_init(&argc, &argv); }

void shutdown_haskell() { hs_exit(); }

std::vector<Point> get_map(const char* rcsb_id) {
   std::size_t length = 0;

   auto* aa_pts = static_cast<Point*>(
      getMap(const_cast<char*>(rcsb_id), &length)
   );

   // ensure the foreign array is freed automatically.
   std::unique_ptr<Point, decltype(&freePoints)> 
      owner(aa_pts, &freePoints);

   if (length == 0) { return {}; }

   if (aa_pts == nullptr) { 
      throw std::runtime_error("Failed to retrieve points");
   }

   // copy the foreign array into a C++ vector.points
   return std::vector<Point>(aa_pts, aa_pts + length);
}
