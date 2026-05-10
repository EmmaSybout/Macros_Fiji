// ===== Parameters =====
zoomFactor = 0.3;            
scaleBarLength_um = 500;           
scaleBarColor = "Black";     
scaleBarHeight = 4;          
scaleBarFontSize = 18;       
scaleBarLocation = "[Lower Right]";  // use square brackets for location

// ===== Ask for input/output folders =====
inputFolder = getDirectory("Choose input folder with JPEG images");
outputFolder = getDirectory("Choose output folder for processed images");

// ===== Process all JPEG images =====
list = getFileList(inputFolder);

for (i = 0; i < list.length; i++) {
    if (endsWith(list[i], ".jpg") || endsWith(list[i], ".jpeg")) {
        open(inputFolder + list[i]);
        origWidth = getWidth();
        origHeight = getHeight();

        newWidth = round(origWidth * zoomFactor);
        newHeight = round(origHeight * zoomFactor);
        x = round((origWidth - newWidth) / 2);
        y = round((origHeight - newHeight) / 2);
        makeRectangle(x, y, newWidth, newHeight);
        run("Crop");

        run("Set Scale...", "distance=1 known=1.344 pixel=1 unit=um");
        run("Scale Bar...", "width=" + scaleBarLength_um + 
                             " height=" + scaleBarHeight + 
                             " font=" + scaleBarFontSize + 
                             " color=" + scaleBarColor + 
                             " location=" + scaleBarLocation + 
                             " bold overlay");

        saveAs("Jpeg", outputFolder + list[i]);
        close();
    }
}

print("Batch processing complete!");