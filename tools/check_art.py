"""Check the exported kit, including a material property that survives glTF export."""

import json
import struct
from pathlib import Path


def main() -> None:
    glb = Path(__file__).resolve().parent.parent / "art" / "dragon_kit.glb"
    data = glb.read_bytes()
    magic, version, length = struct.unpack_from("<4sII", data)
    assert (magic, version, length) == (b"glTF", 2, len(data)), "Invalid GLB header"
    chunk_length, chunk_type = struct.unpack_from("<I4s", data, 12)
    assert chunk_type == b"JSON", "GLB must begin with a JSON chunk"
    document = json.loads(data[20 : 20 + chunk_length])

    materials = {material["name"]: material for material in document["materials"]}
    coat = materials["Dachshund coat"]["pbrMetallicRoughness"]
    assert abs(coat["roughnessFactor"] - 0.68) < 1e-6, "Coat roughness changed in glTF"

    meshes = {mesh["name"]: mesh for mesh in document["meshes"]}
    for name in ("head", "straight", "turn", "tail"):
        assert name in meshes, f"Missing dachshund piece: {name}"
        assert any(
            document["materials"][part["material"]]["name"] == "Dachshund coat"
            for part in meshes[name]["primitives"]
        ), f"{name} is missing its scripted coat"
    assert "bone" in meshes, "Missing bone model"
    assert any(
        document["materials"][part["material"]]["name"] == "Ivory bone"
        for part in meshes["bone"]["primitives"]
    ), "Bone is missing its ivory material"

    # Godot's glTF coordinates put Blender's +Y along -Z. Each piece must reach
    # the cell boundary at every opening so a neighbor can join without a gap.
    def reaches(name: str, axis: int, edge: float) -> bool:
        bound = "min" if edge < 0 else "max"
        return any(
            abs(document["accessors"][part["attributes"]["POSITION"]][bound][axis] - edge) < 1e-6
            for part in meshes[name]["primitives"]
        )

    for name, axis, edge in (
        ("head", 2, 0.5),
        ("straight", 2, -0.5),
        ("straight", 2, 0.5),
        ("turn", 2, 0.5),
        ("turn", 0, 0.5),
        ("tail", 2, -0.5),
    ):
        assert reaches(name, axis, edge), f"{name} does not reach its connector at {axis=} {edge=}"
    print("Kit export checked: four connecting dachshund pieces, bone, coat roughness 0.68")


if __name__ == "__main__":
    main()
