//
//  main.cpp
//  Check Max Supported OpenGL version (on non-apple devices)
//
//  Created by CGIS on 25/09/2023.
//  Copyright 2023 CGIS. All rights reserved.
//

#if defined (__APPLE__)
#define GLFW_INCLUDE_GLCOREARB
#else
#define GLEW_STATIC
#include <GL/glew.h>
#endif

#include <GLFW/glfw3.h>

#include <glm/glm.hpp>//core glm functionality
#include <glm/gtc/matrix_transform.hpp>//glm extension for generating common transformation matrices
#include <glm/gtc/type_ptr.hpp>

#include <string>
#include <vector>

#include "stb_image.h"
#include "Shader.hpp"
#include "Camera.hpp"
#include "Model3D.hpp"
#include "SkyBox.hpp"

int glWindowWidth = 800;
int glWindowHeight = 600;
int retina_width, retina_height;
GLFWwindow* glWindow = NULL;

struct Flake {float speed, phase;};

const int NUM_FLAKES = 7000;
std::vector<glm::vec3> snowPos(NUM_FLAKES);   // pozitia fiecarui fulg
std::vector<Flake> flakes(NUM_FLAKES);        // proprietatile lui
GLuint snowVAO, snowVBO;
gps::Shader snowShader;
bool snowEnabled = false;

gps::Model3D trainModel;
bool trainRunning = true;
float trainAngle = 0.0f;                        // pozitia pe cerc, in grade
float trainSpeed = 40.0f;                       // grade pe secunda
glm::vec3 trackCenter(0.08f, 1.40f, -0.98f);      // centrul sinei 
float trackRadius = 0.75f;                       // raza sinei 

const int SHADOW_SIZE = 4096;
GLuint shadowFBO, shadowMap;
gps::Shader depthShader;

glm::vec3 lightDir(-80.0f, 20.0f, 100.0f);   // direcția spre soare

glm::vec3 spotPos(-2.64f, 2.70f, -1.66f);     // becul lămpii 
glm::vec3 spotDir(1.0f, -1.0f, 1.0f);    // direcția: în jos 45 de grade
glm::vec3 spotColor(1.0f, 0.85f, 0.6f);

glm::vec3 starPos(2.0f, 4.22f, -1.55f);       // pozitia stelei 
glm::vec3 starColor(1.0f, 0.8f, 0.3f);     // auriu

gps::SkyBox mySkyBox;
gps::Shader skyboxShader;

gps::Camera myCamera(glm::vec3(0.0f, 3.0f, 0.0f), //pozitia camerei
                     glm::vec3(0.0f, 3.0f, -1.0f), //in ce directie se uita
                     glm::vec3(0.0f, 1.0f, 0.0f)); //up vector
float cameraSpeed = 0.07f;
bool presentationMode = false;

float sceneScale = 1.0f;
glm::vec3 sceneTrans(0.0f);
float sceneAngle = 0.0f;

float presentAngle = 0.0f;                       // grade
float presentSpeed = 20.0f;                      // grade pe secunda
glm::vec3 presentPos(0.0f, 3.0f, 0.0f);

gps::Model3D doorModel;
gps::Model3D windowModel;
gps::Model3D giftModel;
gps::Model3D capacModel;
gps::Model3D ornamentModel;

bool openGift = false;
glm::vec3 giftPos(1.74f, 1.35f, -0.77);    //pozitia cadoului si a capacului
float lidAngle = 0.0f;
int giftState = 0;                  // 0 = nimic, 1 = se deschide, 2 = zboara globul, 3 = gata
float giftTimer = 0.0f;
bool ornamentVisible = false;
glm::vec3 ornamentStart, ornamentTarget, ornamentPos;
glm::vec3 ridicareCapac(0.0f, 0.0f, 0.0f);

bool doorOpen = false;
float doorAngle = 0.0f;   // 0 = inchisa, 90 = deschisa

bool pressedKeys[1024];
float delta = 1.0f;

bool firstMouse = true;
float lastX = 400.0f, lastY = 300.0f;

gps::Model3D camera;
gps::Model3D plane;
gps::Shader cameraShader;

glm::vec3 lightPos(20.0f, 4.0f, 10.0f);
glm::vec3 lightColor(1.0f, 0.6f, 0.25f);

bool fireOn = true;
glm::vec3 firePos(3.0f, 1.55f, 0.42f);     // baza focului 
float fireWidth = 0.25f;                 // cat de lat e focul

const int NUM_FIRE = 300;
std::vector<glm::vec4> fire(NUM_FIRE);   // xyz = pozitie, w = varsta (0..1)
GLuint fireVAO, fireVBO;
gps::Shader fireShader;

bool smoothShading = true;

bool freeMode = false;
const float walkHeight = 3.0f;
const float CAM_RADIUS = 0.2f;

struct AABB { float minX, maxX, minZ, maxZ; };

const float DOOR_MIN = -2.75f, DOOR_MAX = -1.75f;   // golul usii (pe peretele +Z)

const std::vector<AABB> walls = {
    {-3.07f,   -2.87f,   -2.68f,  2.69f},   // stanga
    { 2.89f,    3.09f,   -2.68f,  2.69f},   // dreapta
    {-3.07f,    3.09f,   -2.68f, -2.48f},   // spate
    {-3.07f,    DOOR_MIN, 2.49f,  2.69f},   // fata, stanga usii
    { DOOR_MAX, 3.09f,    2.49f,  2.69f}    // fata, dreapta usii
};
const AABB doorBox = { DOOR_MIN, DOOR_MAX, 2.49f, 2.69f };

bool hits(const glm::vec3& p, const AABB& b) {
    return p.x + CAM_RADIUS > b.minX && p.x - CAM_RADIUS < b.maxX &&
        p.z + CAM_RADIUS > b.minZ && p.z - CAM_RADIUS < b.maxZ;
}

bool collides(const glm::vec3& p) {
    for (const AABB& w : walls)
        if (hits(p, w)) return true;
    return doorAngle < 85.0f && hits(p, doorBox);   // usa inchisa blocheaza
}

float randomRange(float a, float b) {
    return a + (b - a) * (rand() / (float)RAND_MAX);
}

void keyboardCallback(GLFWwindow* window, int key, int scancode, int action, int mode) {

    if (key == GLFW_KEY_ESCAPE && action == GLFW_PRESS) {

        glfwSetWindowShouldClose(window, GL_TRUE);
    }
    if (key == GLFW_KEY_N && action == GLFW_PRESS)
        snowEnabled = !snowEnabled;

    if (key == GLFW_KEY_P && action == GLFW_PRESS) {
        glm::vec3 p = myCamera.getCameraPosition();
        printf("x=%.2f  y=%.2f  z=%.2f\n", p.x, p.y, p.z);
    }

    if (key == GLFW_KEY_K && action == GLFW_PRESS)
        fireOn = !fireOn;

    if (key == GLFW_KEY_F && action == GLFW_PRESS &&
        !hits(myCamera.getCameraPosition(), doorBox))
        doorOpen = !doorOpen;

    if (key == GLFW_KEY_T && action == GLFW_PRESS)
        trainRunning = !trainRunning;

    if (key == GLFW_KEY_G && action == GLFW_PRESS && !openGift) {
        openGift = true;                        // marcat ca deschis, nu se mai repeta
        giftState = 1;
        ornamentTarget = glm::vec3(1.7f, 2.0f, -1.2f);     
    }
    if (key == GLFW_KEY_O && action == GLFW_PRESS)
        presentationMode = !presentationMode;

    if (key == GLFW_KEY_1 && action == GLFW_PRESS) glPolygonMode(GL_FRONT_AND_BACK, GL_FILL);   // solid
    if (key == GLFW_KEY_2 && action == GLFW_PRESS) glPolygonMode(GL_FRONT_AND_BACK, GL_LINE);   // wireframe
    if (key == GLFW_KEY_3 && action == GLFW_PRESS) glPolygonMode(GL_FRONT_AND_BACK, GL_POINT);  // poligonal (puncte)

    if (key == GLFW_KEY_Q && action == GLFW_PRESS)
        freeMode = !freeMode;
    
    if (key == GLFW_KEY_4 && action == GLFW_PRESS)
        smoothShading = !smoothShading;   // smooth <-> flat (poligonal)

    if (key >= 0 && key < 1024) {
        if (action == GLFW_PRESS)
            pressedKeys[key] = true;
        else if (action == GLFW_RELEASE)
            pressedKeys[key] = false;
    }

    if (key == GLFW_KEY_R && action == GLFW_PRESS) {
        sceneScale = 1.0f;
        sceneTrans = glm::vec3(0.0f);
        sceneAngle = 0.0f;
    }

}

void mouseCallback(GLFWwindow* window, double xpos, double ypos) {
    if (firstMouse) {
		lastX = (float)xpos;
		lastY = (float)ypos;
		firstMouse = false;
	}

	float xoffset = (float)xpos - lastX;
	float yoffset = (float)ypos - lastY;
	lastX = (float)xpos;
	lastY = (float)ypos;

	float sensitivity = 0.07f;
	xoffset *= sensitivity;
	yoffset *= sensitivity;

    if (!presentationMode)
        myCamera.rotate(yoffset, xoffset);
}

void processMovement()
{
    glm::vec3 oldPos = myCamera.getCameraPosition();

    if (!presentationMode) {
        if (pressedKeys[GLFW_KEY_W]) myCamera.move(gps::MOVE_FORWARD, cameraSpeed * delta);
        if (pressedKeys[GLFW_KEY_S]) myCamera.move(gps::MOVE_BACKWARD, cameraSpeed * delta);
        if (pressedKeys[GLFW_KEY_A]) myCamera.move(gps::MOVE_LEFT, cameraSpeed * delta);
        if (pressedKeys[GLFW_KEY_D]) myCamera.move(gps::MOVE_RIGHT, cameraSpeed * delta);
    }

    if (!freeMode) {
        glm::vec3 newPos = myCamera.getCameraPosition();
        glm::vec3 result = oldPos;
        result.y = walkHeight;                       // nu zbori
        newPos.y = walkHeight;

        if (collides(oldPos)) {
            result = newPos;                         // daca ai ramas blocat intr-un perete, te lasa sa iesi
        }
        else {
            if (!collides(glm::vec3(newPos.x, walkHeight, oldPos.z))) result.x = newPos.x;
            if (!collides(glm::vec3(result.x, walkHeight, newPos.z))) result.z = newPos.z;
        }
        myCamera.setCameraPosition(result);
    }

    // animația ușii
    float target = doorOpen ? 90.0f : 0.0f;
    float step = 2.0f * delta;
    if (doorAngle < target) doorAngle = glm::min(doorAngle + step, target);
    if (doorAngle > target) doorAngle = glm::max(doorAngle - step, target);

    // transformari scena
    if (pressedKeys[GLFW_KEY_Z]) sceneScale *= (1.0f - 0.01f * delta);   // micsoreaza
    if (pressedKeys[GLFW_KEY_X]) sceneScale *= (1.0f + 0.01f * delta);   // mareste
    sceneScale = glm::clamp(sceneScale, 0.1f, 10.0f);

    if (pressedKeys[GLFW_KEY_LEFT])      sceneTrans.x -= 0.03f * delta;
    if (pressedKeys[GLFW_KEY_RIGHT])     sceneTrans.x += 0.03f * delta;
    if (pressedKeys[GLFW_KEY_UP])        sceneTrans.z -= 0.03f * delta;
    if (pressedKeys[GLFW_KEY_DOWN])      sceneTrans.z += 0.03f * delta;
}

void updateGift(float dt) {
    if (giftState == 1) {                          // capacul se deschide
        ridicareCapac = glm::vec3(0.0f, 0.5f, 0.0f);
        lidAngle += 90.0f * dt;
        if (lidAngle >= 90.0f) {
            lidAngle = 90.0f;                     // ramane deschis
            giftState = 2;
            giftTimer = 0.0f;
            ornamentStart = giftPos + glm::vec3(0.0f, 0.3f, 0.0f);
            ornamentPos = ornamentStart;
            ornamentVisible = true;
        }
    }
    else if (giftState == 2) {                     // globul zboara spre brad
        giftTimer += dt;
        float t = glm::min(giftTimer / 2.0f, 1.0f);
        ornamentPos = glm::mix(ornamentStart, ornamentTarget, t);
        ornamentPos.y += 0.5f * sin(t * 3.14159f);
        if (t >= 1.0f) giftState = 3;              // ramane in brad
    }
}

void initShadow() {
    glGenFramebuffers(1, &shadowFBO);
    glGenTextures(1, &shadowMap);
    glBindTexture(GL_TEXTURE_2D, shadowMap);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_DEPTH_COMPONENT24, SHADOW_SIZE, SHADOW_SIZE, 0, GL_DEPTH_COMPONENT, GL_FLOAT, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_BORDER);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_BORDER);
    float border[] = { 1.0f, 1.0f, 1.0f, 1.0f };
    glTexParameterfv(GL_TEXTURE_2D, GL_TEXTURE_BORDER_COLOR, border);

    glBindFramebuffer(GL_FRAMEBUFFER, shadowFBO);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, shadowMap, 0);
    glDrawBuffer(GL_NONE);
    glReadBuffer(GL_NONE);
    glBindFramebuffer(GL_FRAMEBUFFER, 0);

    depthShader.loadShader("shaders/depth.vert", "shaders/depth.frag");
}

void drawObjects(gps::Shader& shader) {
    shader.useShaderProgram();
    GLint loc = glGetUniformLocation(shader.shaderProgram, "model");

    // casa
    glm::mat4 m(1.0f);
    glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
    camera.Draw(shader);

    // usa
    glm::vec3 doorPos(-2.25f, 1.3f, 2.6f);
    glm::vec3 hinge = doorPos + glm::vec3(-0.5f, 0.0f, 0.0f);
    m = glm::translate(glm::mat4(1.0f), hinge);
    m = glm::rotate(m, glm::radians(doorAngle), glm::vec3(0.0f, 1.0f, 0.0f));
    m = glm::translate(m, -hinge);
    m = glm::translate(m, doorPos);
    m = glm::rotate(m, glm::radians(90.0f), glm::vec3(0.0f, 1.0f, 0.0f));
    m = glm::scale(m, glm::vec3(0.95f, 0.95f, 0.95f));
    glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
    doorModel.Draw(shader);

    // trenuletul
    m = glm::translate(glm::mat4(1.0f), trackCenter);
    m = glm::rotate(m, glm::radians(trainAngle), glm::vec3(0.0f, 1.0f, 0.0f));
    m = glm::translate(m, glm::vec3(trackRadius, 0.0f, 0.0f));
    m = glm::rotate(m, glm::radians(90.0f), glm::vec3(0.0f, 1.0f, 0.0f));
    glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
    trainModel.Draw(shader);

    // cutia
    m = glm::translate(glm::mat4(1.0f), giftPos);
    m = glm::scale(m,glm::vec3(0.2f));
    glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
    giftModel.Draw(shader);

    // capacul, rotit in jurul balamalei
    m = glm::translate(glm::mat4(1.0f), giftPos + ridicareCapac);
    m = glm::rotate(m, glm::radians(lidAngle), glm::vec3(1.0f, 0.0f, 0.0f));
    m = glm::scale(m, glm::vec3(0.2f));
    glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
    capacModel.Draw(shader);

    // globul
    if (ornamentVisible) {
        m = glm::translate(glm::mat4(1.0f), ornamentPos);
        m = glm::scale(m, glm::vec3(0.1f));
        glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
        ornamentModel.Draw(shader);
    }

    // planul
    m = glm::translate(glm::mat4(1.0f), glm::vec3(-35.0f, -3.0f, -200.0f));
    m = glm::scale(m, glm::vec3(19.0f));
    glUniformMatrix4fv(loc, 1, GL_FALSE, glm::value_ptr(m));
    plane.Draw(shader);
}

void initSnow() {
    for (int i = 0; i < NUM_FLAKES; i++) {
        snowPos[i] = glm::vec3(randomRange(-250, 250), 100.0f, randomRange(-250, 250)); //toti fulgii incep de sus
        flakes[i] = { randomRange(1.0f, 3.0f), randomRange(0.0f, 6.28f) };  //viteza cu care cad, cat se leagana
    }

    glGenVertexArrays(1, &snowVAO);
    glGenBuffers(1, &snowVBO);
    glBindVertexArray(snowVAO);
    glBindBuffer(GL_ARRAY_BUFFER, snowVBO);
    glBufferData(GL_ARRAY_BUFFER, NUM_FLAKES * sizeof(glm::vec3), snowPos.data(), GL_DYNAMIC_DRAW);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, sizeof(glm::vec3), (void*)0);
    glBindVertexArray(0);

    snowShader.loadShader("shaders/snowShader.vert", "shaders/snowShader.frag");
}

void updateSnow(float dt, float time) {
    for (int i = 0; i < NUM_FLAKES; i++) {
        glm::vec3& p = snowPos[i];
        p.y -= flakes[i].speed * dt;
        p.x += sin(time + flakes[i].phase) * 0.5f * dt;

        if (p.y < 0.0f)
            p = glm::vec3(randomRange(-250, 250), 100.0f, randomRange(-250, 250));
    }
    glBindBuffer(GL_ARRAY_BUFFER, snowVBO);
    glBufferSubData(GL_ARRAY_BUFFER, 0, NUM_FLAKES * sizeof(glm::vec3), snowPos.data());
}

void drawSnow(const glm::mat4& view, const glm::mat4& projection) {
    snowShader.useShaderProgram();
    glUniformMatrix4fv(glGetUniformLocation(snowShader.shaderProgram, "view"), 1, GL_FALSE, glm::value_ptr(view));
    glUniformMatrix4fv(glGetUniformLocation(snowShader.shaderProgram, "projection"), 1, GL_FALSE, glm::value_ptr(projection));

    glEnable(GL_PROGRAM_POINT_SIZE);
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glDepthMask(GL_FALSE);

    glBindVertexArray(snowVAO);
    glDrawArrays(GL_POINTS, 0, NUM_FLAKES);
    glBindVertexArray(0);

    glDepthMask(GL_TRUE);
    glDisable(GL_BLEND);
}

bool initOpenGLWindow()
{
    if (!glfwInit()) {
        fprintf(stderr, "ERROR: could not start GLFW3\n");
        return false;
    }
    
    //punem versiunea de OpenGL pe care lucram: 4.1
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 1);
    glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GL_TRUE);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

    glfwWindowHint(GLFW_SCALE_TO_MONITOR, GLFW_TRUE);

    glWindow = glfwCreateWindow(glWindowWidth, glWindowHeight, "Scena de Craciun - Proiect", NULL, NULL);
    if (!glWindow) {
        fprintf(stderr, "ERROR: could not open window with GLFW3\n");
        glfwTerminate();
        return false;
    }

    glfwSetInputMode(glWindow, GLFW_CURSOR, GLFW_CURSOR_DISABLED);

    //glfwSetWindowSizeCallback(glWindow, windowResizeCallback);
    glfwSetKeyCallback(glWindow, keyboardCallback);
    glfwSetCursorPosCallback(glWindow, mouseCallback);
    
    glfwMakeContextCurrent(glWindow);

    glfwSwapInterval(1); 

#if !defined (__APPLE__)
    // start GLEW extension handler
    glewExperimental = GL_TRUE;
    glewInit();
#endif
    
    // get version info
    const GLubyte* renderer = glGetString(GL_RENDERER); // get renderer string
    const GLubyte* version = glGetString(GL_VERSION); // version as a string
    printf("Renderer: %s\n", renderer);
    printf("OpenGL version supported %s\n", version);

    //for RETINA display 
    glfwGetFramebufferSize(glWindow, &retina_width, &retina_height);
    return true;
}

glm::vec4 newFlame(float age) {
    return glm::vec4(firePos.x + randomRange(-fireWidth, fireWidth),firePos.y,
        firePos.z + randomRange(-fireWidth, fireWidth),age);
}

void initFire() {
    for (int i = 0; i < NUM_FIRE; i++)
        fire[i] = newFlame(randomRange(0.0f, 1.0f));

    glGenVertexArrays(1, &fireVAO);
    glGenBuffers(1, &fireVBO);
    glBindVertexArray(fireVAO);
    glBindBuffer(GL_ARRAY_BUFFER, fireVBO);
    glBufferData(GL_ARRAY_BUFFER, NUM_FIRE * sizeof(glm::vec4), fire.data(), GL_DYNAMIC_DRAW);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 4, GL_FLOAT, GL_FALSE, sizeof(glm::vec4), (void*)0);
    glBindVertexArray(0);

    fireShader.loadShader("shaders/fire.vert", "shaders/fire.frag");
}

void updateFire(float dt, float time) {
    for (int i = 0; i < NUM_FIRE; i++) {
        glm::vec4& p = fire[i];
        p.w += dt * 1.2f;                                   // traieste ~0.8 secunde
        p.y += dt * 0.6f;                                   // urca
        p.x += sin(time * 8.0f + i) * 0.15f * dt;           // unduire
        if (p.w > 1.0f) p = newFlame(0.0f);
    }
    glBindBuffer(GL_ARRAY_BUFFER, fireVBO);
    glBufferSubData(GL_ARRAY_BUFFER, 0, NUM_FIRE * sizeof(glm::vec4), fire.data());
}

void drawFire(const glm::mat4& view, const glm::mat4& projection) {
    fireShader.useShaderProgram();
    glUniformMatrix4fv(glGetUniformLocation(fireShader.shaderProgram, "view"), 1, GL_FALSE, glm::value_ptr(view));
    glUniformMatrix4fv(glGetUniformLocation(fireShader.shaderProgram, "projection"), 1, GL_FALSE, glm::value_ptr(projection));

    glEnable(GL_PROGRAM_POINT_SIZE);
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE);        // aditiv: focul straluceste
    glDepthMask(GL_FALSE);

    glBindVertexArray(fireVAO);
    glDrawArrays(GL_POINTS, 0, NUM_FIRE);
    glBindVertexArray(0);

    glDepthMask(GL_TRUE);
    glDisable(GL_BLEND);
}

void renderScene() {
    float dtSec = delta / 60.0f;

    // ===== 1. harta de umbre (scena vazuta dinspre soare) =====
    glm::mat4 lightSpace =
        glm::ortho(-20.0f, 20.0f, -20.0f, 20.0f, 0.1f, 100.0f) *
        glm::lookAt(glm::normalize(lightDir) * 40.0f, glm::vec3(0.0f), glm::vec3(0.0f, 1.0f, 0.0f));

    depthShader.useShaderProgram();
    glUniformMatrix4fv(glGetUniformLocation(depthShader.shaderProgram, "lightSpaceMatrix"), 1, GL_FALSE, glm::value_ptr(lightSpace));

    glViewport(0, 0, SHADOW_SIZE, SHADOW_SIZE);
    glBindFramebuffer(GL_FRAMEBUFFER, shadowFBO);
    glClear(GL_DEPTH_BUFFER_BIT);
    drawObjects(depthShader);
    glBindFramebuffer(GL_FRAMEBUFFER, 0);

    // ===== 2. desenarea normala =====
    glViewport(0, 0, retina_width, retina_height);
    glClearColor(0.8f, 0.8f, 0.8f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    cameraShader.useShaderProgram();
    GLuint prog = cameraShader.shaderProgram;

    glm::mat4 view;
    if (presentationMode) {
        presentAngle += presentSpeed * dtSec;
        float a = glm::radians(presentAngle);
        glm::vec3 front(sin(a), 0.0f, -cos(a));      // priveste in cerc, pe orizontala
        view = glm::lookAt(presentPos, presentPos + front, glm::vec3(0.0f, 1.0f, 0.0f));
    }
    else {
        view = myCamera.getViewMatrix();
    }
    glm::mat4 projection = glm::perspective(glm::radians(55.0f), (float)retina_width / (float)retina_height, 0.1f, 1000.0f);

    glm::mat4 sceneM = glm::translate(glm::mat4(1.0f), sceneTrans)
        * glm::rotate(glm::mat4(1.0f), glm::radians(sceneAngle), glm::vec3(0.0f, 1.0f, 0.0f))
        * glm::scale(glm::mat4(1.0f), glm::vec3(sceneScale));
    glm::mat4 viewScene = view * sceneM;

    glUniformMatrix4fv(glGetUniformLocation(prog, "view"), 1, GL_FALSE, glm::value_ptr(viewScene));
    glUniformMatrix4fv(glGetUniformLocation(prog, "projection"), 1, GL_FALSE, glm::value_ptr(projection));

    // lumina directionala (soarele)
    glm::vec3 lightDirEye = glm::mat3(viewScene) * lightDir;
    glUniform3fv(glGetUniformLocation(prog, "lightPosEye"), 1, glm::value_ptr(lightDirEye));
    glUniform3fv(glGetUniformLocation(prog, "lightColor"), 1, glm::value_ptr(lightColor));

    // lumina spot (lampa)
    glm::vec3 spotPosEye = glm::vec3(viewScene * glm::vec4(spotPos, 1.0f));
    glm::vec3 spotDirEye = glm::normalize(glm::mat3(viewScene) * spotDir);
    glUniform3fv(glGetUniformLocation(prog, "spotPosEye"), 1, glm::value_ptr(spotPosEye));
    glUniform3fv(glGetUniformLocation(prog, "spotDirEye"), 1, glm::value_ptr(spotDirEye));
    glUniform3fv(glGetUniformLocation(prog, "spotColor"), 1, glm::value_ptr(spotColor));
    glUniform1f(glGetUniformLocation(prog, "cutOff"), cos(glm::radians(22.0f)));
    glUniform1f(glGetUniformLocation(prog, "outerCutOff"), cos(glm::radians(40.0f)));

    // lumina punctiforma (steaua)
    glm::vec3 starPosEye = glm::vec3(viewScene * glm::vec4(starPos, 1.0f));
    glUniform3fv(glGetUniformLocation(prog, "starPosEye"), 1, glm::value_ptr(starPosEye));
    glUniform3fv(glGetUniformLocation(prog, "starColor"), 1, glm::value_ptr(starColor));

    // umbre
    glUniformMatrix4fv(glGetUniformLocation(prog, "lightSpaceMatrix"), 1, GL_FALSE, glm::value_ptr(lightSpace));
    glActiveTexture(GL_TEXTURE3);
    glBindTexture(GL_TEXTURE_2D, shadowMap);
    glUniform1i(glGetUniformLocation(prog, "shadowMap"), 3);

    glUniform1i(glGetUniformLocation(prog, "smoothMode"), smoothShading ? 1 : 0);

    // lumina focului: intensitatea e 0 cand focul e oprit
    float t = (float)glfwGetTime();
    float fireIntensity = fireOn ? 1.0f + 0.15f * sin(t * 13.0f) + 0.1f * sin(t * 7.3f) : 0.0f;
    glm::vec3 fireLightPos = firePos + glm::vec3(0.0f, 0.2f, 0.3f);   // putin in fata
    glm::vec3 fireLightEye = glm::vec3(viewScene * glm::vec4(fireLightPos, 1.0f));
    glUniform3fv(glGetUniformLocation(prog, "firePosEye"), 1, glm::value_ptr(fireLightEye));
    glUniform1f(glGetUniformLocation(prog, "fireIntensity"), fireIntensity);

    // casa, usa, planul
    drawObjects(cameraShader);

    // ===== 3. skybox =====
    mySkyBox.Draw(skyboxShader, view, projection);

    // ===== geam transparent =====
    cameraShader.useShaderProgram();
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glDepthMask(GL_FALSE);
    glDisable(GL_CULL_FACE);

    glm::mat4 wm = glm::translate(glm::mat4(1.0f), glm::vec3(0.0f, 0.5f, -2.7f));
    glUniformMatrix4fv(glGetUniformLocation(prog, "model"), 1, GL_FALSE, glm::value_ptr(wm));
    glUniform1i(glGetUniformLocation(prog, "isGlass"), 1);
    windowModel.Draw(cameraShader);
    glUniform1i(glGetUniformLocation(prog, "isGlass"), 0);

    glDepthMask(GL_TRUE);
    glDisable(GL_BLEND);

    // ===== 4. ninsoare/tren/foc =====
    float now = (float)glfwGetTime();
    if (trainRunning)
        trainAngle += trainSpeed * dtSec;

    if (snowEnabled) {
        updateSnow(dtSec, now);
        drawSnow(view, projection);
    }

    if (fireOn) {
        updateFire(dtSec, now);
        drawFire(viewScene, projection);
    }

    updateGift(dtSec);
}

void cleanup() {
    glfwDestroyWindow(glWindow);
    //close GL context and any other GLFW resources
    glfwTerminate();
}

int main(int argc, const char * argv[]) {

    if (!initOpenGLWindow()) {
        glfwTerminate();
        return 1;
    }

    std::vector<const GLchar*> faces;
    faces.push_back("skybox/posx.jpg");
    faces.push_back("skybox/negx.jpg");
    faces.push_back("skybox/posy.jpg");
    faces.push_back("skybox/negy.jpg");
    faces.push_back("skybox/posz.jpg");
    faces.push_back("skybox/negz.jpg");
    mySkyBox.Load(faces);

    skyboxShader.loadShader("shaders/skyboxShader.vert", "shaders/skyboxShader.frag");

    glEnable(GL_DEPTH_TEST); // enable depth-testing
    glDepthFunc(GL_LESS); // depth-testing interprets a smaller value as "closer"
    glFrontFace(GL_CCW); // GL_CCW for counter clock-wise

    cameraShader.loadShader("shaders/shaderStart.vert", "shaders/shaderStart.frag");
    cameraShader.useShaderProgram();

    //initialize the projection matrix
    glm::mat4 projection = glm::perspective(glm::radians(55.0f), (float)retina_width / (float)retina_height, 0.1f, 1000.0f);
    //send matrix data to shader
    GLint projLoc = glGetUniformLocation(cameraShader.shaderProgram, "projection");
    glUniformMatrix4fv(projLoc, 1, GL_FALSE, glm::value_ptr(projection));

    camera.LoadModel("objects/craciun.obj");
    plane.LoadModel("objects/plane.obj");
    doorModel.LoadModel("objects/usa.obj");
    windowModel.LoadModel("objects/fereastra.obj");
    trainModel.LoadModel("objects/tren.obj");
    giftModel.LoadModel("objects/cutie.obj");
    capacModel.LoadModel("objects/capac.obj");
    ornamentModel.LoadModel("objects/glob.obj");

    initSnow();
    initShadow();
    initFire();

    double lastFrameTime = glfwGetTime();
    
    while (!glfwWindowShouldClose(glWindow)) {
        double currentTime = glfwGetTime();
        delta = (float)(currentTime - lastFrameTime) * 60.0f;
        lastFrameTime = currentTime;
        processMovement();
        renderScene();

        glfwSwapBuffers(glWindow);
        glfwPollEvents();
    }
    
    cleanup();
    return 0;
}
