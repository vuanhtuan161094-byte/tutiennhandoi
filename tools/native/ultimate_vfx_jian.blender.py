import bpy, math, sys
from mathutils import Vector
args=sys.argv[sys.argv.index('--')+1:]; out=args[0]
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene; scene.render.engine='BLENDER_EEVEE_NEXT'; scene.render.resolution_x=384; scene.render.resolution_y=1152; scene.render.resolution_percentage=100
scene.render.film_transparent=True; scene.render.image_settings.file_format='PNG'; scene.render.image_settings.color_mode='RGBA'; scene.view_settings.view_transform='Standard'; scene.view_settings.look='Medium High Contrast'; scene.view_settings.exposure=0; scene.view_settings.gamma=1
scene.render.resolution_percentage=100
# Deliberate ink/jade palette, restrained soft sources.
def mat(name,color,metal=0,rough=.35):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True; bs=m.node_tree.nodes.get('Principled BSDF'); bs.inputs['Base Color'].default_value=(*color,1); bs.inputs['Metallic'].default_value=metal; bs.inputs['Roughness'].default_value=rough; return m
jade=mat('Jade Body',(0.19,.43,.36),.42,.24); pale=mat('Jade Edge',(.61,.81,.72),.34,.2); ink=mat('Ink Shadow',(.035,.075,.06),.2,.42); mist=mat('Ink-Mist Wrap',(.13,.27,.23),.1,.38)
# Blade is a tapered double edged diamond section, point to +Y; camera faces from -Z.
verts=[(-.045,-.15,0),(-.20,.0,0),(-.155,2.65,0),(0,3.32,0),(.155,2.65,0),(.20,.0,0),(.045,-.15,0),(0,2.8,.045),(0,.0,.045)]
faces=[(0,1,8),(1,2,7,8),(2,3,7),(3,4,7),(4,5,8,7),(5,6,8),(6,0,8),(0,1,2,3,4,5,6)]
mesh=bpy.data.meshes.new('Double bevel jian blade'); mesh.from_pydata(verts,[],faces); mesh.materials.append(jade); mesh.materials.append(pale); ob=bpy.data.objects.new('Hero Celestial Jian',mesh); bpy.context.collection.objects.link(ob)
for i,p in enumerate(mesh.polygons): p.material_index=1 if i in (2,3) else 0
bev=ob.modifiers.new('Soft jade edge highlights','BEVEL'); bev.width=.018; bev.segments=2
# Raised dark spine and a quiet pale central groove.
def cube(name,loc,scale,material,bevel=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=bpy.context.object; o.name=name; o.dimensions=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(material)
 if bevel: m=o.modifiers.new('Rounded edges','BEVEL'); m.width=bevel; m.segments=2
 return o
cube('Ink spine',(0,1.42,.046),(.024,2.62,.018),ink,.006)
cube('Jade fuller',(0,1.34,.059),(.010,2.08,.009),pale,.004)
# Cloud-shaped, asymmetric guard: two swept halves, slightly upturned.
for sign in (-1,1):
 coords=[(0,-.10),(.12,-.07),(.34,.02),(.47,.20),(.42,.24),(.28,.14),(.12,.09),(0,.09)]
 mesh=bpy.data.meshes.new('ink cloud guard mesh'); vs=[(x*sign,y,0) for x,y in coords]; fs=[tuple(range(len(vs)))]; mesh.from_pydata(vs,[],fs); mesh.materials.append(ink); o=bpy.data.objects.new('Cloud guard',mesh); bpy.context.collection.objects.link(o); sol=o.modifiers.new('Guard depth','SOLIDIFY'); sol.thickness=.055; bevel=o.modifiers.new('Guard soften','BEVEL'); bevel.width=.025; bevel.segments=3
# Wrapped grip and small jade knot/pommel.
cube('Grip collar',(0,-.22,.01),(.26,.17,.15),ink,.035)
cube('Jade grip',(0,-.63,.0),(.135,.72,.12),mist,.04)
for i in range(7):
 y=-.34-i*.082
 cube('Silk-dark winding',(0,y,.069),(.14,.018,.016),pale,.005)
cube('Pommel neck',(0,-1.02,.0),(.18,.16,.14),ink,.035)
bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.11,location=(0,-1.19,0)); bpy.context.object.name='Jade pommel'; bpy.context.object.scale=(.7,1.5,.65); bpy.context.object.data.materials.append(jade)
# Tiny ink tassel gives a motion cue without gold ornament.
for i in range(3):
 x=(i-1)*.035; curve=bpy.data.curves.new('ink tassel','CURVE'); curve.dimensions='3D'; curve.bevel_depth=.009; curve.bevel_resolution=2; spl=curve.splines.new('POLY'); spl.points.add(3)
 for j,p in enumerate(spl.points): p.co=(x+.035*math.sin(j*.7+i),-1.25-j*.12,0,1)
 ob=bpy.data.objects.new('Jade silk tassel',curve); bpy.context.collection.objects.link(ob); ob.data.materials.append(mist)
# Camera and area lights.
bpy.ops.object.camera_add(location=(0,.95,10)); cam=bpy.context.object; cam.data.type='ORTHO'; cam.data.ortho_scale=5.25; cam.rotation_euler=(0,0,0); scene.camera=cam
for loc,power,size,color in [((-3,3,4),450,4,(.72,.91,.83)),((3,-1,3),260,3,(.48,.76,.66)),((0,2,-3),400,3,(.75,.9,.82))]:
 bpy.ops.object.light_add(type='AREA',location=loc); l=bpy.context.object; l.data.energy=power; l.data.shape='DISK'; l.data.size=size; l.data.color=color; l.rotation_euler=(Vector((0,1,0))-l.location).to_track_quat('-Z','Y').to_euler()
scene.camera.data.lens=50; scene.render.image_settings.color_depth='8'; scene.render.filepath=out
scene.world.color=(.02,.03,.025)
bpy.ops.render.render(write_still=True)
