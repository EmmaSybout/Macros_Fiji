// =========================================================
// FINAL MACRO — works on ALL Fiji versions
// Select image folder + ROI folder (already unzipped)
// Matches ROIs by filename (C3 -> C3.roi)
// =========================================================

// --- Select image folder ---
imgDir = getDirectory("Choose the folder with IMAGES");

// --- Select folder containing .roi files ---
roiDir = getDirectory("Choose the folder with ROI files (unzipped)");

// --- Read ROI filenames ---
roiFiles = getFileList(roiDir);
roiNames = newArray();

for (i = 0; i < roiFiles.length; i++) {
    name = roiFiles[i];

    if (endsWith(name, ".roi")) {
        base = substring(name, 0, lengthOf(name) - 4);  // remove ".roi"
        roiNames = Array.concat(roiNames, base);
    }
}

// --- Collect image files ---
rawList = getFileList(imgDir);
images = newArray();

for (i = 0; i < rawList.length; i++) {
    name = rawList[i];
    if (endsWith(name, ".jpg") || endsWith(name, ".jpeg") ||
        endsWith(name, ".png") || endsWith(name, ".tif") ||
        endsWith(name, ".tiff"))
        images = Array.concat(images, name);
}

Array.sort(images);

// --- CSV output ---
resultsFile = imgDir + "spheroid_measurements.csv";
header = "Image_Name,Area,Perimeter,Major,Minor,Mean_Diameter,Circularity,Solidity,Blebbing\n";
File.saveString(header, resultsFile);

// --- Measurement settings ---
run("Set Measurements...", "area perimeter feret shape fit display decimal=3");

// --- MAIN LOOP ---
for (i = 0; i < images.length; i++) {

    filename = images[i];
    print("Processing: " + filename);

	// Extract prefix (C3_0.jpg → C3)
	pos = indexOf(filename, "_");
	if (pos >= 0)
	    prefix = substring(filename, 0, pos);
	else
	    prefix = filename;

    // Find matching ROI by filename
    matched = -1;
    for (r = 0; r < roiNames.length; r++) {
        if (prefix == roiNames[r]) {
            matched = r;
            break;
        }
    }

    if (matched == -1) {
        print("ERROR: No ROI found for prefix: " + prefix);
        continue;
    }

    // Load ROI
    roiManager("Reset");
    roiManager("Open", roiDir + roiNames[matched] + ".roi");

    // Open image
    open(imgDir + filename);
    run("Set Scale...", "distance=1 known=1.344 pixel=1 unit=um");

    // Measure
    roiManager("Select", 0);
    run("Clear Results");
    run("Measure");

    if (nResults != 1) {
        print("Measurement failed for " + filename);
        close();
        continue;
    }

    // Extract measurements
    area        = getResult("Area", 0);
    perimeter   = getResult("Perim.", 0);
    major       = getResult("Major", 0);
    minor       = getResult("Minor", 0);
    circularity = getResult("Circ.", 0);
    solidity    = getResult("Solidity", 0);

    meanDiameter = (major + minor) / 2;
    blebbing     = 1 - solidity;

    // Save line
    line = filename + "," +
           area + "," + perimeter + "," +
           major + "," + minor + "," +
           meanDiameter + "," +
           circularity + "," +
           solidity + "," +
           blebbing;

    File.append(line + "\n", resultsFile);

    close();
}

print("DONE — Saved to: " + resultsFile);