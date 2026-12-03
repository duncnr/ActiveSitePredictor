#include "boundary.h"

#include <HsFFI.h>
#include "ASPLib_stub.h"

#include <cstddef>
#include <memory>
#include <stdexcept>
#include <type_traits>

void init_haskell(int argc, char** argv) {
	hs_init(&argc, &argv);
}

void free_haskell() {
	hs_exit();
}

std::vector<Point> get_map(const char* rcsb_id, int top) {
	std::size_t length = 0;

	auto* aa_pts = static_cast<Point*>(
		getMap(const_cast<char*>(rcsb_id), top, &length)
	);

	// ensure the foreign array is freed automatically
	std::unique_ptr<Point, decltype(&freePoints)>
		owner(aa_pts, &freePoints);

	if (length == 0) { return {}; }

	if (aa_pts == nullptr) {
		throw std::runtime_error("FAILED TO RETRIEVE POINTS");
	}

	// copy the foreign array into a c vector.points
	return std::vector<Point>(aa_pts, aa_pts + length);
}
