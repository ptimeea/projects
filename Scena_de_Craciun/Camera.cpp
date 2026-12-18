#include "Camera.hpp"

namespace gps {

    //Camera constructor
    Camera::Camera(glm::vec3 cameraPosition, glm::vec3 cameraTarget, glm::vec3 cameraUp) {
        //TODO
        this->cameraPosition = cameraPosition;
        this->cameraTarget = cameraTarget;
        this->cameraUpDirection = cameraUp;
        this->cameraFrontDirection = glm::normalize(cameraTarget - cameraPosition);
        this->cameraRightDirection = glm::normalize(glm::cross(this->cameraFrontDirection, this->cameraUpDirection));
    }

    //return the view matrix, using the glm::lookAt() function
    glm::mat4 Camera::getViewMatrix() {
        //TODO
        glm::mat4 viewMatrix = glm::lookAt(this->cameraPosition, this->cameraPosition + this->cameraFrontDirection, this->cameraUpDirection);
        return viewMatrix;
    }

    glm::vec3 Camera::getCameraPosition(){
        return this->cameraPosition;
    }

    //update the camera internal parameters following a camera move event
    void Camera::move(MOVE_DIRECTION direction, float speed) {
        //TODO
        glm::mat4 viewMatrix = this->getViewMatrix();
        switch (direction) {
        case MOVE_FORWARD:
            cameraPosition += this->cameraFrontDirection * speed;
            break;
        case MOVE_BACKWARD:
            cameraPosition -= cameraFrontDirection * speed;
            break;
        case MOVE_RIGHT:
            cameraPosition += cameraRightDirection * speed;
            break;
        case MOVE_LEFT:
            cameraPosition -= cameraRightDirection * speed;
            break;
        default:
            break;
        }

    }

    void Camera::setCameraPosition(glm::vec3 position) {
        cameraPosition = position;
    }

    //update the camera internal parameters following a camera rotate event
    //yaw - camera rotation around the y axis
    //pitch - camera rotation around the x axis
    void Camera::rotate(float pitch, float yaw) {
        //TODO
        float currentPitch = glm::degrees(glm::asin(glm::clamp(cameraFrontDirection.y, -1.0f, 1.0f)));
        float currentYaw = glm::degrees(atan2(-cameraFrontDirection.x, -cameraFrontDirection.z));

        currentPitch += pitch;
        currentYaw += yaw;

        // Blocheaza pitch-ul intre -89 si 89 grade ca sa nu se dea imaginea peste cap
        if (currentPitch > 89.0f) {
            currentPitch = 89.0f;
        }
        if (currentPitch < -89.0f) {
            currentPitch = -89.0f;
        }

        float radPitch = glm::radians(currentPitch);
        float radYaw = glm::radians(currentYaw);

        glm::vec3 front;
        front.x = -cos(radPitch) * sin(radYaw);
        front.y = sin(radPitch);
        front.z = -cos(radPitch) * cos(radYaw);

        this->cameraFrontDirection = glm::normalize(front);

        glm::vec3 worldUp(0.0f, 1.0f, 0.0f);
        this->cameraRightDirection = glm::normalize(glm::cross(this->cameraFrontDirection, worldUp));
        this->cameraUpDirection = glm::normalize(glm::cross(this->cameraRightDirection, this->cameraFrontDirection));
    }
}