
// render structure
const logBox = document.getElementById('log');
const startBtn = document.getElementById('startBtn');
const dockerBtn = document.getElementById('dockerBtn');
const retryBtn = document.getElementById('retryBtn');
const exitBtn = document.getElementById('exitBtn');

function log(msg) {
  logBox.textContent += msg + '\n';
  logBox.scrollTop = logBox.scrollHeight;
}

// Loading progress functions
let totalSteps = 7;  // update this number based on actual steps
let currentStep = 0;

function setLoading(show, message = '') {
  const loader = document.getElementById('loading');
  const text = document.getElementById('progressText');
  if (loader) loader.style.display = show ? 'flex' : 'none';
  if (text && message) text.textContent = message;
  
  if (!show) updateProgress(0); // Reset if hiding
}

function updateProgressStep(message = '') {
  currentStep++;
  const percent = Math.min((currentStep / totalSteps) * 100, 100);
  updateProgress(percent, message);
}

function updateProgress(percent, message = '') {
  const bar = document.getElementById('progressFill');
  const text = document.getElementById('progressText');
  if (bar) bar.style.width = `${percent}%`;
  if (text && message) text.textContent = message;
}

//--------- Start installation function
async function startInstaller() {
  setLoading(true, 'Checking Docker...');
  currentStep = 0; // reset progress
  
  startBtn.disabled = true;
  resetBtn.disabled = true; // disable Remove App Data
  retryBtn.style.display = 'none';
  dockerBtn.style.display = 'none';
// Check Docker status (step 1)
log('🔍 Checking Docker status...');
try {
    const docker = await window.electronAPI.checkDocker();

    if (!docker.installed) {
      log(
        '❌ Docker is not installed.\n' +
        '👉 Please install Docker Desktop from:\n' +
        'https://www.docker.com/products/docker-desktop\n'
      );
      retryBtn.style.display = 'inline-block';
	  setLoading(false, 'Docker not installed'); //step 1 stop
      return;
    }

    if (!docker.running) {
      log('⚠️ Docker is installed but not running.\n👉 Please start Docker.\n');
      dockerBtn.style.display = 'inline-block';
	  setLoading(false, 'Docker not running'); //step 1 stop
      return;
    } 

log(`✅ Docker is running.\n🔢 Version Info:\n${docker.version.trim()}\n`);
updateProgressStep('Docker is running'); // step 1 ok


// ---- Cross-platform WSL logic ----
let wslInstalledNow = false; // track if installed during this run

if (window.electronAPI.platform === 'win32') {
  try {
    log('🔍 Checking for WSL installation...');
    setLoading(true, 'Checking WSL...');

    const wsl = await window.electronAPI.checkWSL();
    if (wsl.supported && !wsl.installed) {
      log('❌ WSL not installed. Installing WSL... This may take several minutes.\n');
      setLoading(true, 'Installing WSL...');

      const install = await window.electronAPI.installWSL();
      if (install.success) {
        log(`✅ ${install.message}\n`);
        wslInstalledNow = true;
      } else {
        log(`❌ ${install.message}\n`);
        setLoading(false, 'WSL installation failed');
        retryBtn.style.display = 'inline-block';
        return;
      }
    } else if (wsl.supported && wsl.installed) {
      log('✅ WSL is already installed.\n');
    } else {
      log('⚠️ WSL check skipped (unsupported system).\n');
    }
  } catch (err) {
    log(`⚠️ Error while checking/installing WSL: ${err.message}\n`);
  } finally {
    setLoading(false, 'WSL check complete');
  }
} else {
  log('ℹ️ WSL check skipped — not a Windows system.\n');
}

await continueInstallation(wslInstalledNow);

} catch (err) {
    log(`❌ Unexpected error checking Docker: ${err.message || err}\n`);
    retryBtn.style.display = 'inline-block';
	setLoading(false, 'Docker error'); //step 1 stop
  } finally {
    // Re-enable the start button just in case
    startBtn.disabled = false;
  }
}

  


//--------- Continue function after Docker installed
// If Docker is running pull GV image (step 2)
 async function continueInstallation(wslInstalledNow = false) {
  const imageName = 'sarlago/shiny-docker-genomicviewer2'; // Docker image name
  
  log(`🐳 Pulling Docker image: ${imageName}...`);
  setLoading(true, 'Pulling Docker image...'); // step 2 start
  const pull = await window.electronAPI.pullDockerImage(imageName);

  if (!pull.success) {
    log(`❌ Docker image pull failed: ${pull.error}\n`);
	setLoading(false, 'Failed to pull image'); //step 2 stop
    return;
  }

  log('✅ Docker image pulled.\n');
  updateProgressStep('Image pulled'); // step 2 ok

// Operation cancelled if no folder selected
  const location = await window.electronAPI.chooseLauncherLocation();
  if (location.canceled) {
    log('⚠️ Operation cancelled by user.\n');
	setLoading(false, 'User cancelled'); // step 2 stop
    return;
  }
  
// Copy bat or sh file to execute the Docker container in a user defined folder (step 3)
  updateProgressStep('Launcher location selected'); // step 3 start
  
  const launcherSaved = await window.electronAPI.saveLauncherFile({ scriptPath: location.scriptPath, platform: location.platform });
  if (!launcherSaved.success) {
    log(`❌ Failed to save startup script file: ${launcherSaved.error}\n`);
	setLoading(false, 'Failed to save launcher'); // step 3 stop
    return;
  }

  log(`📁 Omnium Genomic Viewer startup script saved to: ${location.scriptPath}\n`);
  updateProgressStep('Launcher saved'); // step 3 ok

// Copy config file to user selected directory (step 4)

  const configSaved = await window.electronAPI.copyConfigFile({ dataDir: location.dataDir });
  if (!configSaved.success) {
    log(`❌ Failed to copy config file: ${configSaved.error}\n`);
	setLoading(false, 'Failed to copy config'); // step 4 stop
    return;
  }

  log(`✅ Config file saved to: ${location.dataDir}\n`);
  updateProgressStep('Config copied'); // step 4 ok
  
// Copy example data in data folder inside of user specified folder (step 5)  
  const dataCopied = await window.electronAPI.copyExampleData({ dataDir: location.dataDir });
if (!dataCopied.success) {
  log(`⚠️ Failed to copy  example data: ${dataCopied.error}\n`);
  setLoading(false, 'Failed to copy example data'); //step 5 stop
} else {
  log(`📁 Example data copied to ${location.dataDir}\n`);
  updateProgressStep('Example data copied'); // step 5 ok
}

// Create Desktop shortcut (step 6)
  const shortcut = await window.electronAPI.createShortcut({ scriptPath: location.scriptPath });
  if (shortcut.success) {
    log('🔗 Desktop shortcut created.\n');
	 updateProgressStep('Shortcut created'); // step 6 ok
  } else {
    log('⚠️ Failed to create desktop shortcut.\n');
	setLoading(false, 'Failed create shortcut'); //step 6 stop
  }

// Installation Complete message (step 7)
if (wslInstalledNow) {
  log('⚠️ WSL was installed during this setup.\n🔁 Please restart your computer to complete installation.\n');
}

log('🎉 Installation complete!\n');
setLoading(false, wslInstalledNow ? 'Done — Restart required' : 'Done');
exitBtn.style.display = 'inline-block';
resetBtn.disabled = false; // allow removing data again after installation
}
//------------------------Buttons
// Start installation button
startBtn.addEventListener('click', startInstaller);

// Open Docker Desktop button
dockerBtn.addEventListener('click', async () => {
  dockerBtn.disabled = true;
  const result = await window.electronAPI.openDockerDesktop();

  if (result.success) {
    log('🔄 Attempting to start Docker Desktop...\n');
    setTimeout(startInstaller, 10000); // wait then retry
  } else {
    log('❌ Could not open Docker Desktop: ' + result.error);
  }
});

// Retry button
retryBtn.addEventListener('click', () => {
  log('🔁 Retrying Docker check...\n');
  retryBtn.style.display = 'none';
  dockerBtn.style.display = 'none';
  startInstaller();
});

// Finish button
exitBtn.addEventListener('click', () => {
  window.electronAPI.exitApp();
});


// ----------------------------
// Remove App Data Button
// ----------------------------
const resetBtn = document.getElementById('resetApp');

if (resetBtn) {
  resetBtn.addEventListener('click', async () => {
    const ok = confirm(
      'This will permanently delete all application data, shortcuts, and launcher files.\n\nContinue?'
    );
    if (!ok) return;

    resetBtn.disabled = true
	startBtn.disabled = true; // disable Start Installation

    try {
      const result = await window.electronAPI.removeAppData();

      if (result.success) {
        alert('All application data removed.\nYou may now delete the app.');
        window.close();
      } else {
        alert('Failed to remove data:\n' + result.error);
        resetBtn.disabled = false;
      }
    } catch (err) {
      alert('Unexpected error:\n' + err.message);
      resetBtn.disabled = false;
    }
  });
}
