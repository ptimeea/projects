# Scena de Crăciun

Aplicație 3D în timp real, realizată în **C++** cu **OpenGL 4.1 (core profile)**, ca proiect pentru cursul de Prelucrare Grafică. Scena reprezintă o cameră de Crăciun la apus, cu vedere spre exterior, prin care utilizatorul poate umbla liber.

![Scena](docs/scena.png)


## Funcționalități

**Iluminare și umbre**
- Lumină direcțională (soare de apus) cu **umbre dinamice** (shadow mapping, 4096², PCF 3×3)
- Lumină **spot** (lampa de pe birou) cu con moale și **umbre proprii** (hartă de adâncime cu proiecție perspectivă)
- Lumini punctiforme: steaua din brad și focul din semineu (cu pâlpâire)
- Model de iluminare Blinn-Phong, corecție gamma

**Efecte**
- Ninsoare (sistem de particule)
- Foc în semineu (particule cu blending aditiv, aprindere/stingere lină)
- Geam transparent (alpha blending)
- Skybox

**Animații**
- Ușă care se deschide/închide (rotație în jurul balamalei)
- Trenuleț pe șină circulară, cu pornire/oprire
- Cadou cu capac care se deschide, din care iese un glob ce zboară în brad

**Cameră și interacțiune**
- Cameră liberă (WASD + mouse) cu **coliziuni** cu pereții și ușa
- Mod zbor liber (fără coliziuni)
- Cameră de prezentare (rotație automată)
- Scalare, translație și rotație a întregii scene
- Moduri de vizualizare: solid, wireframe, puncte, smooth / flat
- Viteze independente de FPS (delta time)

## Comenzi

| Tastă / acțiune | Efect |
|---|---|
| **W A S D** | mișcare cameră |
| **Mouse** | rotire privire |
| **Q** | mers cu coliziuni ↔ zbor liber |
| **F** | deschide / închide ușa |
| **G** | deschide cadoul (o singură dată) |
| **T** | pornește / oprește trenulețul |
| **N** | pornește / oprește ninsoarea |
| **K** | aprinde / stinge focul |
| **O** | cameră de prezentare |
| **1** | mod solid |
| **2** | mod wireframe |
| **3** | mod puncte |
| **4** | smooth ↔ flat |
| **Z / X** | micșorează / mărește scena |
| **Săgeți** | translatează scena |
| **Shift + săgeți** | rotește scena |
| **R** | resetează transformările scenei |
| **P** | afișează poziția camerei în consolă |
| **Esc** | închide aplicația |

## Cerințe

- Placă video cu suport **OpenGL 4.1**
- Compilator C++ cu suport C++11 sau mai nou (Visual Studio 2019+ recomandat)
- Biblioteci: [GLFW](https://www.glfw.org/), [GLEW](http://glew.sourceforge.net/) (static), [GLM](https://github.com/g-truc/glm), [stb_image](https://github.com/nothings/stb)

## Structura proiectului

```
├── main.cpp                # logica aplicației, animații, particule, coliziuni
├── Camera.hpp / .cpp       # cameră (gps::Camera)
├── Shader.hpp / .cpp       # încărcare shadere (gps::Shader)
├── Model3D.hpp / .cpp      # încărcare .obj (gps::Model3D, gps::Mesh)
├── SkyBox.hpp / .cpp       # skybox (gps::SkyBox)
├── shaders/
│   ├── shaderStart.vert/.frag   # iluminare, umbre, transparență
│   ├── depth.vert/.frag         # hartă de adâncime (umbre)
│   ├── skyboxShader.vert/.frag
│   ├── snowShader.vert/.frag    # zăpadă
│   └── fire.vert/.frag          # foc
├── objects/                # modele .obj/.mtl și texturi
└── skybox/                 # imaginile skybox-ului
```

## Cum funcționează (pe scurt)

- **Umbre:** scena se desenează întâi din punctul de vedere al luminii într-o textură de adâncime (FBO). La desenarea finală, fiecare fragment își compară adâncimea cu cea din hartă. Soarele folosește proiecție ortografică, lampa folosește proiecție perspectivă.
- **Particule:** zăpada și focul sunt seturi de puncte (`GL_POINTS`) actualizate pe CPU și desenate cu shadere proprii. Focul folosește blending aditiv și o vârstă a particulei care controlează culoarea și transparența.
- **Transparență:** geamul se desenează după obiectele opace și skybox, cu `GL_BLEND`, în afara hărții de umbre.
- **Coliziuni:** pereții sunt dreptunghiuri (AABB) în planul orizontal, testate separat pe X și pe Z, ceea ce permite alunecarea pe pereți. Ușa închisă adaugă un dreptunghi suplimentar în golul peretelui.
- **Delta time:** vitezele se înmulțesc cu timpul real dintre cadre, deci scena rulează la fel pe orice calculator.

## Limitări cunoscute

- Lumina punctiformă (steaua, focul) nu are umbre.
- Coliziunile se fac doar cu pereții și ușa, nu și cu mobilierul.
- Modelele cu mai multe materiale trebuie împărțite pe materiale în Blender, pentru că încărcătorul folosește un singur material per obiect.
- Dimensiunea maximă a punctelor (`gl_PointSize`) depinde de driver și poate diferi între plăcile video.

## Credite

- Modele 3D: realizate în Blender / https://www.cgtrader.com/search?keywords=&file_types%5B%5D=12&licenses%5B%5D=exclude_ai_generated&licenses%5B%5D=exclude_3d_print&price%5Bfrom%5D=0&price%5Bto%5D=0 
- Texturi: https://www.cgtrader.com/search?keywords=&file_types%5B%5D=12&licenses%5B%5D=exclude_ai_generated&licenses%5B%5D=exclude_3d_print&price%5Bfrom%5D=0&price%5Bto%5D=0
- Skybox: (https://www.humus.name/index.php?page=Cubemap&item=Vindelalven)
- Cod de bază: materialele de laborator ale cursului de Prelucrare grafică din cadrul Facultății de Automatică și Calculatoare

## Autor

[Pușcă Timeea] · [30233] · [UTCN/AC]

