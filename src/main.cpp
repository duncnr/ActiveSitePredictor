#include "app.h"
#include "boundary.h"

#include <iostream>

// haskell include
// #include <inttypes.h>
// extern "C" {
// 	// TODO: Ideally we would have the build system generate these
// 	extern void hs_init(int* argc, char** argv[]);
// 	extern void hs_exit(void);
// 	extern int32_t haskell_add(int32_t a1, int32_t a2);
// }

int main(int argc, char* argv[]) {
   if (argc != 2) {
      std::cerr << "Usage: " << argv[0] << " <PDB ID>\n";
      return 1;
   }

	initialize_haskell(argc, argv);

   int status = 0;

   try {
      std::vector<Point> points = get_map(argv[1]);
      std::cout << "Number of points: " << points.size() << '\n';
      for (const Point& p : points) {
         std::cout << p.x << ", " << p.y << ", " << p.z << '\n';
      }
   } 
   catch (const std::exception& e) {
      std::cerr << e.what() << '\n';
      status = 1;
   }

   shutdown_haskell();

	App app = App(); // TODO: graceful exit
	app.loop();

	return status;
}
