#include "app.h"
#include "boundary.h"

#include <iostream>

int main(int argc, char* argv[]) {
	if (argc != 3) {
		std::cerr 
         << "Usage: " << argv[0] << " <PDB ID>\n"
         << "Usage: " << argv[0] << " <NUMBER OF PREDICTIONS\n"; 
		return 1;
	}

	init_haskell(argc, argv);

	int status = 0;
	std::vector<glm::vec4> points_c = {};
	try {
		std::vector<Point> points = get_map(argv[1], std::stoi(argv[2]));
		printf("Number of points: %ull", points.size());
		points_c.resize(points.size());

		for (int i = 0; i < points.size(); i++) {
			auto& point = points[i];
			points_c[i] = glm::vec4(point.x, point.y, point.z, point.f);
		}
	}
	catch (const std::exception& e) {
		std::cerr << e.what() << '\n';
		status = 1;
	}

	App app = {};
	app.points = points_c;
	app.loop();

	free_haskell();

	return status;
}
