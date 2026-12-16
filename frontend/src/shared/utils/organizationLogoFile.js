/**
 * What POST /api/v1/organization/logo accepts. The server checks the real file content again; these checks
 * only give a quick, clear answer. SVG is refused by the server because it can carry script.
 */
export const LOGO_ACCEPT = "image/png,image/jpeg,image/webp";
export const LOGO_HINT = "PNG, JPG or WebP · max 2 MB · at least 64×64 px";
const MAX_BYTES = 2 * 1024 * 1024;
const MIN_SIDE = 64;

const dimensionsOf = (file) => new Promise((resolve) => {
  const url = URL.createObjectURL(file);
  const image = new Image();
  const done = (value) => { URL.revokeObjectURL(url); resolve(value); };
  image.onload = () => done({ width: image.naturalWidth, height: image.naturalHeight });
  image.onerror = () => done(null);
  image.src = url;
});

/** Resolves to a message for the user, or "" when the file can be uploaded as an institute logo. */
export async function validateLogoFile(file) {
  if (!LOGO_ACCEPT.split(",").includes(file.type)) return "Please upload a PNG, JPG or WebP image.";
  if (file.size > MAX_BYTES) return "Logo must be 2 MB or smaller.";
  const size = await dimensionsOf(file);
  if (!size) return "This image couldn't be opened. Please choose another file.";
  if (size.width < MIN_SIDE || size.height < MIN_SIDE) return "Logo should be at least 64×64 pixels.";
  return "";
}
