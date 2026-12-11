
# Espresso XR

An interactive XR training simulator for using an espresso machine, developed with Godot.

**Name:** Susanna Perkins

**Student Number:** C23389191

**Class Group:** TU856/4 General Computer Science. Games Engines

**Video:**

[![Espresso XR Demo](https://img.youtube.com/vi/W5ZiH01Co4g/0.jpg)](https://www.youtube.com/watch?v=W5ZiH01Co4g)


## Description of the project

Espresso XR is an interactive virtual reality training experience developed using Godot for the Meta Quest 3. The project aims to teach learners the fundamental steps involved in preparing espresso using a traditional espresso machine.

Learners interact with virtual coffee-making equipment using hand tracking and natural hand gestures. They are guided through the process of grinding coffee beans, tamping the coffee grounds, locking the portafilter into the machine, positioning the cup and extracting espresso.

The experience provides step-by-step instructions, a progress checklist, visual hints and educational feedback to help learners understand both the correct procedure and the purpose behind each step. Incorrect interactions provide feedback to guide the learner towards the correct action.

Animations, spatial sound effects, particle effects and background music are used to create an engaging and immersive coffee-making environment. Once an espresso has been prepared, the learner can empty the cup and remove the used coffee grounds to repeat the process.

<p align="center">
  <img width="450" alt="Espresso preparation checklist during development" src="https://github.com/user-attachments/assets/6ee8ebd7-9e77-42d2-8a52-971151b54e79" />
 />
</p>

<p align="center">
  <em>Development of the espresso preparation checklist instructions and equipment pieces.</em>
</p>

## Instructions for use

The experience is designed for the Meta Quest 3 using hand tracking, without the need for physical controllers. All interactions are performed using the right hand.

### Hand Gestures

- **Fist:** Close your hand around the portafilter or tamper to pick it up.
- **Open hand:** Release the fist gesture to let go of the equipment.
- **Index pinch:** Pinch your index finger and thumb together around the cup handle to pick up the cup. Release the pinch to let go.
- **Button press:** Use your index finger to touch the buttons on the espresso machine.

### Preparing an Espresso

1. **Grinding:** Pick up the empty portafilter and place it into the grinder holder. Press the grind button and wait for the grinding process to finish.
2. **Tamping:** Remove the portafilter from the grinder. Pick up the tamper and position it above the coffee grounds to compress them.
3. **Locking:** Pick up the portafilter and position it underneath the group head. The portafilter will automatically rotate and lock into place.
4. **Positioning the cup:** Pick up the espresso cup using the pinch gesture and place it underneath the group head.
5. **Extraction:** Press the extraction button and wait for the espresso to pour into the cup.

Throughout the experience, follow the on-screen instructions and progress checklist. Feedback is provided when an incorrect action is attempted or a preparation step is completed.

### Preparing Another Espresso

- Pick up the cup and turn it upside down to empty it.
- Remove the portafilter, turn it upside down and shake it to remove the used coffee grounds.
- Once both items have been emptied, the preparation process can be repeated.

## How it works

### Hand Tracking and Object Interaction

The project uses the Godó Hands starter project as a foundation for hand tracking and gesture detection on the Meta Quest 3.

Custom GDScript scripts were developed to allow the learner to grab, move and release equipment. Collision areas detect when the learner's fingertips are in contact with an object, while hand pose signals determine whether the correct gesture is being performed.

When an object is grabbed, its position and rotation relative to the hand are stored using transforms. This allows the object to follow the learner's hand while maintaining its original grabbing position and orientation.

### Espresso Preparation and State Management

The portafilter uses an enumeration to represent the different stages of coffee preparation:

- `EMPTY` – Ready to receive coffee grounds.
- `GROUND` – Contains loose coffee grounds.
- `TAMPED` – Contains compressed coffee grounds.
- `LOCKED` – Secured in the espresso machine.
- `EXTRACTED` – Contains used coffee grounds.

These states are checked before allowing certain interactions, ensuring that the learner follows the correct preparation process. Boolean variables are also used to track object placement, grabbing and whether an action is currently in progress.

### Collision Detection and Object Placement

Godot's `Area3D` and `CollisionShape3D` nodes are used to detect interactions between the equipment. `Marker3D` nodes define precise positions and orientations for equipment placement.

This allows objects to automatically snap into the correct positions, simplifying interactions that would otherwise require very precise hand movements in virtual reality.

### Animations and Particle Effects

Godot tweens are used to create smooth animations for tamping the coffee grounds, rotating the portafilter into its locked position and animating instructional labels.

GPU particles simulate espresso pouring from the machine. Particle collision detection prevents the espresso particles from continuing through the cup.

Different visual representations of the coffee grounds are displayed depending on the current state of the portafilter.

### Instructions and Learning Feedback

A dynamic progress checklist updates as the learner completes each preparation step. Contextual instructions, warnings and educational messages are displayed using `Label3D` nodes.

Timers control how long messages remain visible, while a message identification system prevents older timers from prematurely hiding newer instructions.

### Audio

Spatial audio is implemented using `AudioStreamPlayer3D` nodes to provide sound effects for grinding, tamping, locking the portafilter and extracting espresso.

A separate `AudioStreamPlayer` provides continuous background jazz music. Sound effects are synchronised with animations and interactions to make the experience more immersive and responsive.

### Resetting the Experience

Vector mathematics is used to determine whether the cup or portafilter is being held upside down. The dot product between the object's local upward direction and the world's upward direction determines its tilt.

The movement speed of the portafilter is also calculated to detect a shaking motion when removing used coffee grounds.

Once the cup and portafilter have been emptied, the progress checklist resets, allowing the learner to repeat the preparation process without restarting the application.

## List of classes/assets in the project

### Scripts

| Class/asset | Source |
|---|---|
| `portalifter_head.gd` | Self-written – Portafilter grabbing, placement, state management, locking and removal of used coffee grounds |
| `cup.gd` | Self-written – Cup grabbing, positioning, filling and emptying |
| `tamper.gd` | Self-written – Tamper interaction and animated compression of coffee grounds |
| `grinder.gd` | Self-written – Coffee grinding logic and validation |
| `grinder_hint.gd` | Self-written – Animated contextual placement hint |
| `group_head.gd` | Self-written – Espresso extraction logic, particle effects and interaction validation |
| `espresso_instructions.gd` | Self-written – Dynamic progress checklist and preparation reset |
| `instructions_label.gd` | Self-written – Contextual instructions, warnings and timed educational feedback |
| `GrindCoffee.gd` | Adapted from Godó Hands button interaction code |
| `ExtractEspressoButton.gd` | Adapted from Godó Hands button interaction code |
| `button.gd` | From [Godó Hands](https://github.com/skooter500/hands) |
| `hand.gd` | From [Godó Hands](https://github.com/skooter500/hands) |
| `xr_camera_3d.gd` | From [Godó Hands](https://github.com/skooter500/hands) |

### Scenes and 3D Assets

| Class/asset | Source |
|---|---|
| `godó_hands.tscn` | Modified from [Godó Hands](https://github.com/skooter500/hands) to incorporate the espresso preparation environment |
| `EspressoMachine.tscn` | Self-created using Godot CSG nodes |
| `cup.tscn` | Self-created using Godot CSG nodes |
| `tamperScene.tscn` | Self-created using Godot CSG nodes |
| Portafilter model | Self-created using Godot CSG nodes |
| Grinder model | Self-created using Godot CSG nodes |
| Coffee grounds and espresso liquid models | Self-created using Godot CSG nodes |
| Espresso pouring particle effect | Self-created using Godot GPU particles |
| Instructional labels and progress checklist | Self-created using Godot Label3D nodes |
| Espresso machine buttons | Adapted from [Godó Hands](https://github.com/skooter500/hands) |

### Audio Assets

| Class/asset | Source |
|---|---|
| `GRIND.wav` | Coffee grinding sound – [Freesound](https://freesound.org/people/jimmybombimmy/sounds/368603/) |
| `EXTRACTION.wav` | Espresso extraction sound – [Pixabay](https://pixabay.com/sound-effects/household-espresso-machine-78082/) |
| `TAMP.wav` | Tamping sound – [Freesound](https://freesound.org/people/sokworks/sounds/868498/) |
| `SPILL.wav` | Liquid spilling sound – [Freesound](https://freesound.org/people/Braleven/sounds/319418/) |
| `PLOP.wav` | Object placement sound – [Freesound](https://freesound.org/people/davdud101/sounds/150501/) |
| `PLACE_FILTER.wav` | Portafilter placement sound – [Freesound](https://freesound.org/people/Squirrel_404/sounds/664624/) |
| `ATTACH_FILTER.wav` | Portafilter locking sound – [Freesound](https://freesound.org/people/sokworks/sounds/868470/) |
| `BUTTON.ogg` | Button press sound – [Freesound](https://freesound.org/people/Blankened/sounds/846145/) |
| `JAZZ.ogg` | Background jazz music – [Freesound](https://freesound.org/people/szegvari/sounds/570347/) |

### External Libraries and Addons

| Class/asset | Source |
|---|---|
| Godó Hands | [Bryan Duggan – Godó Hands](https://github.com/skooter500/hands) |
| Godot XR Tools | [Godot XR Tools](https://github.com/GodotVR/godot-xr-tools) |
| Godot OpenXR Vendors | [Godot OpenXR Vendors](https://github.com/GodotVR/godot_openxr_vendors) |
| Hand Pose Detector | [Malcolm Nixon – Hand Pose Detector](https://github.com/Malcolmnixon/GodotHandPoseDetector) |
| CSG Blockout | External addon included in the starter project |
| Debug Draw 3D | External addon included in the starter project |

## References

### Starter Project and Libraries

- [Godó Hands – Bryan Duggan](https://github.com/skooter500/hands) – Starter project used as the foundation for XR setup, hand tracking, gesture recognition and holographic button interactions.
- [Godot XR Tools](https://github.com/GodotVR/godot-xr-tools) – XR interaction library included in the starter project.
- [Godot OpenXR Vendors](https://github.com/GodotVR/godot_openxr_vendors) – Support for OpenXR and Meta Quest functionality.
- [Hand Pose Detector – Malcolm Nixon](https://github.com/Malcolmnixon/GodotHandPoseDetector) – Hand pose and gesture recognition.

### Lecture Notes and Learning Resources

The following lecture resources provided by Bryan Duggan were consulted during development:
- [Tank Shooting Presentation](https://github.com/skooter500/xr26/blob/main/notes/tank_shooting_presentation.md) – Referenced when developing the GPU particle effect for espresso extraction.
- [GPU Particles Tutorial](https://github.com/skooter500/xr26/blob/main/notes/gpu_particles_tutorial.md) – Reference for particle systems and their configuration.
- [Vectors](https://github.com/skooter500/xr26/blob/main/notes/vectors.pdf) – Reference for vector mathematics used in object orientation and movement detection.
- [Tweens](https://github.com/skooter500/xr26/blob/main/notes/tweens.pdf) – Reference for creating smooth animations for equipment interactions and instructional hints.
- [Tween Easing](https://github.com/skooter500/xr26/blob/main/notes/images/tween_easing.svg) – Reference for tween interpolation and easing.
- [Godot Quick Reference](https://github.com/skooter500/csresources/blob/main/godot_ref.pdf) – Reference for Godot editor shortcuts and controls.

### Tutorials and Documentation

- [Godot CSG YouTube Tutorial](https://youtu.be/ke5KpqcoiIU) – Reference for creating 3D models using constructive solid geometry.
- [Godot Engine Documentation](https://docs.godotengine.org/en/stable/) – General reference for Godot nodes, GDScript and engine functionality.

### Espresso Machine Research

- [Espresso Machine Parts, Names and Diagram – Sliding Motion](https://slidingmotion.com/espresso-machine-parts-names-diagram/) – Reference for identifying espresso machine components, understanding their terminology and informing the design of the virtual espresso machine.

### Audio Assets

- [Audio, adding sound effects- Godot Docs](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer3d.html)
- All external audio assets are credited individually in the Audio Assets table above.

### AI-Assisted Development

Minimal ChatGPT and Claude usage during development to assist with explaining Godot functionality, debugging java sdk errors, for rewording coffee instructions and directions for using a Quest3.

## What I am most proud of in the assignment

I am particularly proud of how accurately I recreated the appearance and feel of preparing espresso in virtual reality. I enjoyed experimenting with CSG shapes and combining simple geometric primitives in creative ways to produce realistic-looking equipment, without relying on externally sourced 3D models.

I am also proud of the animations and interactions throughout the experience, particularly the tamping animation, the rotation of the portafilter into its locked position and the ability to empty the cup by tilting it. Using tweens and predefined placement markers allowed me to create smooth, precise interactions without requiring the learner to perform every movement perfectly. This was an intentional design decision to make the experience more accessible whilst maintaining the accuracy of the preparation process.

Another aspect I am proud of is the structure of my code. I aimed to follow object-oriented programming principles by separating responsibilities between the different equipment scripts. Centralising the coffee preparation states within the portafilter script allowed other objects to query and update its state without maintaining duplicate variables or validation logic. This helped make the code more maintainable and reduced the risk of inconsistent states.

Finally, I am proud of the corrective instructions and educational feedback. Rather than simply preventing incorrect actions, the experience explains what the learner should do next and provides information about the purpose of each preparation step. Combined with the animations, spatial audio and visual feedback, I feel this creates an engaging and satisfying learning experience.

## What I learned

Throughout this assignment, I developed a much stronger understanding of Godot, XR development and the application of programming and mathematical concepts within an interactive 3D environment.

### Programming and Software Design

- **Object-oriented programming:** Improved my understanding of inheritance, encapsulation, separation of concerns and modularity. I learned how to organise individual objects into scripts with distinct responsibilities, whilst allowing different instances to communicate and interact through functions and signals.
- **State management:** Learned how to use enumerations to represent distinct stages of a process, centralise state-related logic and avoid unnecessary duplication or conflicting states.
- **Signals:** Developed a better understanding of event-driven programming and how signals allow nodes to respond to gestures, collisions and button interactions without continuously checking for every event.
- **Asynchronous execution:** Learned how to use `await` to sequence animations, timers and audio playback without blocking the rest of the experience.

### Mathematics and Physics

- **Transformations:** Developed a stronger understanding of local and global coordinate systems, transformation matrices, relative positions and rotations. I applied inverse transforms to maintain an object's position and orientation relative to the learner's hand when grabbed.
- **Vectors:** Learned how vector operations can solve practical interaction problems. In particular, I used normalised vectors and dot products to determine whether objects were sufficiently tilted or inverted.
- **Movement and velocity:** Used changes in position over time to calculate movement speed and detect the shaking motion required to remove used coffee grounds.
- **Gravity and particle physics:** Learned how gravity, initial velocity, emission direction, spread and particle collisions can be configured to simulate a convincing stream of espresso.

### Audio

I learned how to implement spatial and non-spatial audio, adjust volume using the logarithmic decibel (dB) scale and convert audio files into Godot-compatible formats. I developed an understanding of the differences between uncompressed WAV files, which are suitable for short, high-quality sound effects, and compressed formats such as OGG and MP3, which offer greater storage efficiency. I also learned how to extract and convert audio from multimedia containers such as MP4 into supported audio formats.

### Godot Nodes and Engine Features

| Node / Feature | What I learned |
|---|---|
| `Node3D` | Working with positions, rotations, transforms and parent-child relationships in 3D space. |
| `CSGBox3D`, `CSGCylinder3D`, `CSGSphere3D` and `CSGTorus3D` | Combining geometric primitives through constructive solid geometry to create detailed models. |
| `Area3D` | Detecting overlapping objects and triggering contextual interactions through signals. |
| `CollisionShape3D` | Defining the physical boundaries used for collision and overlap detection. |
| Collision layers and masks | Controlling which objects detect one another and preventing unintended interactions. |
| `Marker3D` | Defining precise target positions and orientations for automatic object placement and animations. |
| `GPUParticles3D` | Configuring particle emission, gravity, velocity, direction and appearance. |
| `GPUParticlesCollisionBox3D` | Configuring particle collisions to prevent the espresso stream from visibly passing through the cup. |
| `Label3D` | Creating readable instructions, warnings and progress indicators within a 3D environment. |
| `AudioStreamPlayer3D` | Implementing spatial audio and configuring volume, distance attenuation and playback. |
| `AudioStreamPlayer` | Implementing continuous, non-spatial background music. |
| `Tween` | Interpolating properties over time and using easing functions to create smooth, natural-looking animations. |
| Timers | Coordinating interactions, animation sequences and the duration of instructional messages. |

Collision detection was one of the areas in which I gained the most understanding. I learned the distinction between physical collision and overlap detection, how collision shapes relate to their parent nodes, and how collision layers, masks and signals can be used to control interactions between specific objects.

### Git and Version Control

Throughout development, I improved my understanding of Git and GitHub and the importance of incremental development. I developed the habit of implementing a feature, testing it on the headset and committing the changes once I was satisfied that the functionality worked. This allowed me to maintain a history of working versions and made it easier to isolate problems introduced by subsequent changes.

I also encountered difficulties with nested Git repositories early in development, which caused confusion regarding tracked files, repository structure and remote repositories. I learned how to resolve these issues by cloning the project into a clean directory and using Git commands to inspect changes and restore the project to a previous working state.

This gave me practical experience with commands such as `git status`, `git diff`, `git stash`, `git reset`, `git restore` and `git clone`. It also taught me the importance of checking which files are being staged before committing and understanding the consequences of resetting or restoring changes.

### Development Challenges

One challenge I encountered towards the end of development was attempting to introduce left-hand interactions. My existing object interaction scripts were designed around a single hand reference, which was used for gesture detection, collision validation and calculating object transformations. Supporting both hands would have required restructuring the interaction logic to dynamically identify and track which hand was interacting with each object. This taught me the importance of considering extensibility when designing software, even when the initial requirements are relatively simple. I decided to retain right-hand-only interactions to maintain the reliability of the experience.

Another challenge I encountered early in development was understanding how CSG nodes differ from traditional mesh instances. Initially, I attempted to extract and use only the generated mesh from my CSG models, but struggled to integrate this approach successfully. Instead, I adapted my implementation to use the complete CSG nodes as interactive objects, attaching scripts and collision areas directly to them. This improved my understanding of Godot's node-based architecture, scene composition and the relationship between visual geometry, collision detection and object behaviour.

### XR Deployment and Debugging

I gained practical experience in configuring, exporting and deploying applications to the Meta Quest 3. This involved configuring the Android SDK and Java development environment, troubleshooting build and deployment errors, and using ADB to communicate with the headset and interpret device logs.

I also learned the importance of regularly testing on the target hardware, as certain issues involving hand tracking, object placement, audio and rendering were difficult to identify through the Godot editor alone.

### Designing for the Learner

Finally, I learned the importance of designing around the learner. An interaction can be technically correct but unnecessarily difficult to perform in XR. Features such as automatic object placement, smooth animations and corrective feedback helped me understand how technical design decisions can directly improve the usability and educational value of an experience.

---

## Project Proposal

<details>
<summary><strong>Click to expand the original project proposal</strong></summary>

### Project Idea

Espresso XR is an interactive virtual reality experience developed using the Godot Engine. The project aims to teach users the fundamental steps involved in preparing espresso using a traditional espresso machine.

The learner will be placed in a virtual coffee-making environment containing an espresso machine and the necessary equipment. Through hands-on interactions, they will learn how to prepare an espresso, from handling the portafilter and tamping the coffee grounds to operating the machine and extracting the espresso.

The project will focus on simulating the espresso-making process through simplified interactions rather than attempting to recreate the complex mechanical and physical behaviour of a real espresso machine.

### What Will the Learner Learn?

The experience aims to introduce learners to the basic techniques and equipment involved in espresso preparation.

By completing the experience, the learner should be able to:

- Identify essential espresso-making equipment and understand its purpose.
- Understand the importance of correctly dosing and tamping coffee grounds.
- Learn how to prepare and attach a portafilter to an espresso machine.
- Understand the basic extraction process and the importance of extraction time.
- Follow the correct sequence of steps required to prepare an espresso.

### How Will the Learner Learn?

The experience will use interactive, step-by-step instructions to guide the learner through the espresso-making process.

The learner will interact with virtual equipment using XR controllers, allowing them to pick up, position and use objects such as the portafilter, tamper and espresso cup.

The experience will initially guide learners through the preparation process, displaying instructions and visual feedback as they complete each step. Once familiar with the procedure, learners may attempt to prepare an espresso independently, with feedback provided based on their performance.

For example, attempting to extract espresso before the portafilter has been correctly prepared and attached could trigger a warning explaining the required steps.

### Planned Features

- A simplified interactive 3D espresso machine.
- Grabbable equipment, including a portafilter, tamper and espresso cup.
- Interactive coffee preparation steps, including dosing and tamping.
- A simulated espresso extraction process.
- Visual instructions and feedback throughout the experience.
- Sound effects and animations to make interactions more engaging.
- A potential independent practice mode.

### Technologies and Interaction Libraries

The project will be developed using the following technologies:

- **Godot Engine:** The primary game engine used to create the virtual environment, objects and interactions.
- **GDScript:** Used to implement the espresso preparation workflow, object interactions and learning feedback.
- **OpenXR:** Used to support the virtual reality experience on the Meta Quest.
- **Godot XR Tools:** Used to implement interactions such as grabbing, holding and positioning virtual objects.
- **Godot physics and collision detection:** Used to detect interactions between equipment and predefined areas.
- **AnimationPlayer, timers and particle effects:** Used where appropriate to simulate espresso extraction and provide visual feedback.

### Team Members

Susanna Perkins (Individual project)

</details>
