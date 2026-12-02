#pragma once

#include "GLFW/glfw3.h"
#include "glm/ext/scalar_constants.hpp"
#include "window.h"
#define GLM_ENABLE_EXPERIMENTAL
#include <glm/gtx/rotate_vector.hpp>
#include <glm/gtx/quaternion.hpp>
#include <algorithm> // std::sort

inline glm::vec3 euler_2_dir(glm::vec2 rotation, float extrude) {
    glm::vec3 dir;
    dir.x = cos(rotation.x) * cos(rotation.y);
    dir.y = cos(rotation.x) * sin(rotation.y);
    dir.z = sin(rotation.x);
    return glm::normalize(dir) * extrude;
}

// Holds everything together
struct App {
	Window* window = nullptr;
	std::vector<glm::vec4> points = {};
	glm::vec2 rotation = {};
	glm::vec2 mouse_delta = {};
	float extrusion = 10;
	bool init_glfw() {
		//if (glfwPlatformSupported(GLFW_PLATFORM_WAYLAND)) {
		//	glfwInitHint(GLFW_PLATFORM, GLFW_PLATFORM_WAYLAND);
		//}

		return glfwInit();
	}

	void loop() {
		glm::vec3 points_avg = {};
		for (const auto& point : points) {
			points_avg += glm::vec3(point);
		}
		points_avg /= points.size();

		// flagged molecules get priority
		std::sort(points.begin(), points.end(), [](const glm::vec4& a, const glm::vec4& b) {
			return a.w > b.w;
		});

		window->points_avg = points_avg;
		window->points = points;
		while (window && !window->should_close()) {
			static float frametime = 0.0;
			window->camera_pos = euler_2_dir(rotation, extrusion);
			rotation += mouse_delta * frametime;
			rotation.x = glm::clamp(rotation.x, glm::pi<float>() / -2.1f, glm::pi<float>() / 2.1f);
			mouse_delta *= glm::clamp(1.0f - frametime, 0.0f, 1.0f);

			frametime = static_cast<float>(window->draw());
			//printf("frametime (ms): %f\n", frametime * 1000);
		}
	}

	App() {
		if (!init_glfw()) {
			fprintf(stderr, "GLFW Failed to Initialize\n");
			return;
		}

		window = new Window();

		static float& pitch = mouse_delta.x;
		static float& yaw = mouse_delta.y;
		glfwSetCursorPosCallback(window->window, [](GLFWwindow* window, double delta_x, double delta_y) {
			if (glfwGetInputMode(window, GLFW_CURSOR) == GLFW_CURSOR_DISABLED) {
				yaw += delta_x * 0.01;
				pitch += delta_y * 0.01;
				glfwSetCursorPos(window, 0, 0);
			}
		});

		static float& extrusion = this->extrusion;
		glfwSetScrollCallback(window->window, [](GLFWwindow* window, double delta_x, double delta_y) {
			extrusion = glm::max(static_cast<float>(extrusion - delta_y), 1.0f);
		});

		// focusing
		glfwSetKeyCallback(window->window, [](GLFWwindow* window, int key, int scancode, int action, int mods) {
			if (action == GLFW_PRESS && key == GLFW_KEY_ESCAPE) {
				glfwSetInputMode(window, GLFW_CURSOR, GLFW_CURSOR_NORMAL);
			}
		});

		glfwSetMouseButtonCallback(window->window, [](GLFWwindow* window, int button, int action, int mods) {
			if (action == GLFW_PRESS && button == GLFW_MOUSE_BUTTON_LEFT) {
				glfwSetInputMode(window, GLFW_CURSOR, GLFW_CURSOR_DISABLED);
			}
		});
	}

	~App() {
		delete window;

		glfwTerminate();
	}
};
