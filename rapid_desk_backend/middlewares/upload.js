const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Storage config
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    // 💡 Bas ye 3 line ka logic add kiya hai, baaki sab same hai
    let dest = 'uploads/profile/'; 
    if (file.fieldname === 'image') {
      dest = 'uploads/categories/';
    }

    // Folder exist nahi karta toh bana dega (Safety for your existing setup)
    if (!fs.existsSync(dest)) {
      fs.mkdirSync(dest, { recursive: true });
    }
    
    cb(null, dest);
  },
  filename: function (req, file, cb) {
    const ext = path.extname(file.originalname).toLowerCase();

    // Tumhara purana username logic (No Change here)
    const username = (req.body.username || 'user')
      .replace(/\s+/g, '_')
      .replace(/[^a-zA-Z0-9_]/g, '')
      .toLowerCase();

    const unique = Date.now();

    cb(null, `${username}_${unique}${ext}`);
  }
});

const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
});

module.exports = upload;