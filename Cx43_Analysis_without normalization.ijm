dir = getDirectory("Choose folder with images");
list = getFileList(dir);

resultsDir = dir + "Cx43_results/";
File.makeDirectory(resultsDir);

numCheck = 2; // pause first few images
checkCount = 0;

setBatchMode(true);

for (i=0; i<list.length; i++) {
    if (endsWith(list[i], ".tif") && indexOf(list[i], "TxRed") != -1) {
        open(dir + list[i]);
        title = getTitle();

        run("8-bit");
        run("Subtract Background...", "rolling=50");

        getStatistics(area, mean, min, max);
        setMinAndMax(min, max);

        setAutoThreshold("Otsu dark");
        run("Convert to Mask");

        if (checkCount < numCheck) {
            setBatchMode(false);
            resetMinAndMax();
            waitForUser("Check threshold mask: " + title + "\nPress OK to continue");
            setBatchMode(true);
            checkCount++;
        }

        run("Watershed");

        // Analyze particles and create Summary table
        run("Analyze Particles...", "size=0.05-Infinity circularity=0.10-1.00 display summarize");

        // Save the Summary table directly
        savePath = resultsDir + title + "_summary.csv";
        saveAs("Results", savePath);

        close();
        run("Clear Results");
    }
}

setBatchMode(false);
print("Cx43 analysis finished. Summary tables saved in folder: " + resultsDir);