const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");

const app = express();
app.use(express.json());
app.use(cors());

// ✅ MongoDB connection string → now points to "civeye" database
const mongoURI =
  "mongodb+srv://arunm24703_db_user:enMS56i8tuuYvQqU@cluster0.zbwu8nj.mongodb.net/civeye?retryWrites=true&w=majority&appName=Cluster0";

// ✅ Connect to MongoDB
mongoose
  .connect(mongoURI, {
    useNewUrlParser: true,
    useUnifiedTopology: true,
  })
  .then(() => console.log("✅ MongoDB Connected to civeye database"))
  .catch((err) => console.error("❌ MongoDB Connection Error:", err));

const userSchema = new mongoose.Schema({
  firstName: String,
  lastName: String,
  email: { type: String, unique: true },
  password: String,
  mobile: { type: String, unique: true },
  pin: String,
  location: {
    type: {
      type: String,
      enum: ["Point"],
      default: "Point",
    },
    coordinates: {
      type: [Number], // [lng, lat]
      default: [0, 0],
    },
    address: {
      type: String,
      default: "",
    },
  },
});

userSchema.index({ location: "2dsphere" });
// ✅ User model (inside "user" collection in "civeye" DB)
const User = mongoose.model("user", userSchema);

// Define Report Schema with additional fields
const reportSchema = new mongoose.Schema({
  userMobile: String, // who submitted
  imageUrl: String,   // firebase URL
  location: {
    type: {
      type: String,
      enum: ["Point"],
      default: "Point",
    },
    coordinates: {
      type: [Number], // [lng, lat]
      required: true,
    },
    address: {
      type: String,
      default: "",
    },
  },
  createdAt: { type: Date, default: Date.now },
  category: { type: String, required: true },
  description: { type: String, required: true },
  priority: { type: Number, required: true },
  status: { type: String, enum: ['pending', 'in-progress', 'resolved'], default: 'pending' },
  statusColor: { type: String, default: '#FF0000' },
});

const Report = mongoose.model("report", reportSchema);

/* ===========================
   ✅ Community Collection
   =========================== */
const communitySchema = new mongoose.Schema(
  {
    // Community name shown in UI
    name: { type: String, required: true, unique: true, trim: true, maxlength: 120 },

    // Counters (denormalized for fast reads)
    reporterCount: { type: Number, required: true, default: 0, min: 0 },
    reportCount: { type: Number, required: true, default: 0, min: 0 },
    resolvedIssueCount: { type: Number, required: true, default: 0, min: 0 },

    // Optional extras used by the UI
    coverImage: { type: String, default: "", trim: true }, // banner/cover image URL
    joinPolicy: { type: String, enum: ["open", "request", "invite-only"], default: "open" }, // how users join
  },
  { timestamps: true } // createdAt, updatedAt
);

// Model name "community" => collection "communities"
const Community = mongoose.model("community", communitySchema);
/* =========================================== */
app.get("/getCommunities", async (req, res) => {
  try {
    const communities = await Community.find({}, "name").sort({ name: 1 }).lean();
    // returns: [ { _id, name }, ... ]
    res.status(200).json(communities);
  } catch (err) {
    console.error("Error fetching communities:", err);
    res.status(500).json({ message: "Server error" });
  }
});

app.post("/register", async (req, res) => {
  try {
    const { firstName, lastName, email, password, mobile } = req.body;

    if (!firstName || !lastName || !email || !password || !mobile) {
      return res.status(400).json({ message: "All fields are required" });
    }

    const existingUser = await User.findOne({ mobile: mobile });
    if (existingUser) {
      return res.status(400).json({ message: "Mobile number already registered" });
    }

    const newUser = new User({ firstName, lastName, email, password, mobile });
    await newUser.save();

    res.status(201).json({ message: "User registered successfully" });
  } catch (error) {
    if (error.code === 11000) {
      res.status(400).json({ message: "Email already exists" });
    } else {
      console.error("Error saving user:", error);
      res.status(500).json({ message: "Server error" });
    }
  }
});

// ✅ Update PIN API (tolerant matching + correct matchedCount check)
app.post("/setPin", async (req, res) => {
  try {
    const { mobile, pin } = req.body; // expects mobile + pin from Flutter
    if (!mobile || !pin) {
      return res.status(400).json({ message: "Mobile and PIN are required" });
    }

    // Normalize helpers
    const onlyDigits = mobile.replace(/\D/g, "");        // '919962351602' or '9962351602'
    const last10 = onlyDigits.slice(-10);                // '9962351602'
    const e164IN = `+91${last10}`;                       // '+919962351602'

    // Build tolerant query: as-is, digits-only, last 10, +91+last10
    const filter = {
      $or: [
        { mobile: mobile },
        { mobile: onlyDigits },
        { mobile: last10 },
        { mobile: e164IN },
      ],
    };

    const result = await User.updateOne(filter, { $set: { pin } });

    // Use matchedCount (not modifiedCount) to detect existence
    if (result.matchedCount === 0) {
      return res.status(404).json({ message: "User not found" });
    }

    return res.status(200).json({ message: "PIN saved successfully" });
  } catch (error) {
    console.error("Error saving PIN:", error);
    return res.status(500).json({ message: "Server error" });
  }
});
// VERIFY PIN
app.post("/verifyPin", async (req, res) => {
  try {
    let { mobile, pin } = req.body;

    if (!mobile || !pin) {
      return res.status(400).json({ message: "Mobile and PIN are required" });
    }

    // Normalize mobile
    const onlyDigits = mobile.replace(/\D/g, "");
    const last10 = onlyDigits.slice(-10);
    const e164IN = `+91${last10}`;

    const filter = {
      $or: [
        { mobile: mobile },
        { mobile: onlyDigits },
        { mobile: last10 },
        { mobile: e164IN },
      ],
    };

    const user = await User.findOne(filter);

    if (!user) return res.status(404).json({ message: "User not found" });
    if (user.pin !== pin) return res.status(401).json({ message: "Invalid PIN" });

    // ✅ Send back user info
    res.status(200).json({
      message: "PIN verified successfully",
      firstName: user.firstName,
      lastName: user.lastName,
      email: user.email,
      mobile: user.mobile,
    });
  } catch (err) {
    console.error("Error verifying PIN:", err);
    res.status(500).json({ message: "Server error" });
  }
});



// ✅ NEW: Update Location after user picks & confirms it
app.post("/updateLocation", async (req, res) => {
  try {
    const { mobile, lat, lng, address } = req.body;
    if (!mobile || lat == null || lng == null) {
      return res
        .status(400)
        .json({ message: "mobile, lat and lng are required" });
    }

    const onlyDigits = mobile.replace(/\D/g, "");
    const last10 = onlyDigits.slice(-10);
    const e164IN = `+91${last10}`;

    const filter = {
      $or: [
        { mobile: mobile },
        { mobile: onlyDigits },
        { mobile: last10 },
        { mobile: e164IN },
      ],
    };

    const result = await User.updateOne(filter, {
      $set: {
        location: {
          type: "Point",
          coordinates: [Number(lng), Number(lat)], // GeoJSON: [lng, lat]
          address: address || "",
        },
      },
    });

    if (result.matchedCount === 0) {
      return res.status(404).json({ message: "User not found" });
    }

    return res.status(200).json({ message: "Location updated" });
  } catch (err) {
    console.error("Error updating location:", err);
    res.status(500).json({ message: "Server error" });
  }
});

// ✅ User Profile API to fetch dynamic user details using PIN
app.post("/getUserDetails", async (req, res) => {
  try {
    const { pin } = req.body; // Get PIN from the body

    if (!pin) {
      return res.status(400).json({ message: "PIN is required" });
    }

    // Find user by PIN
    const user = await User.findOne({ pin });

    if (!user) return res.status(404).json({ message: "User not found" });

    // Return the user details
    res.status(200).json({
      firstName: user.firstName,
      lastName: user.lastName,
      email: user.email,
      mobile: user.mobile,
      location: user.location,
    });
  } catch (err) {
    console.error("Error fetching user details:", err);
    res.status(500).json({ message: "Server error" });
  }
});

app.post("/createReport", async (req, res) => {
  try {
    let {
      date,            // optional (UI string)
      time,            // optional (UI string)
      description,     // required
      address,         // required (UI address string)
      category,        // required (bucket from UI)
      priority,        // required (1..5)
      mobile,          // optional (will be normalized if provided)
      imageUrl,        // optional (Firebase URL later)
      lat,             // optional for now
      lng,             // optional for now
    } = req.body;

    // Validate minimal required fields coming from the app
    if (!category || !description || priority == null) {
      return res.status(400).json({
        message: "category, description and priority are required",
      });
    }

    // Normalize mobile if provided
    let normalizedMobile = "";
    if (mobile) {
      const digits = String(mobile).replace(/\D/g, "");
      const last10 = digits.slice(-10);
      normalizedMobile = last10 ? `+91${last10}` : "";
    }

    // Coordinates safe-cast; allow saving even without lat/lng
    const safeLng = (lng == null || lng === "") ? 0 : Number(lng);
    const safeLat = (lat == null || lat === "") ? 0 : Number(lat);

    const newReport = new Report({
      userMobile: normalizedMobile,
      imageUrl: imageUrl || "",
      location: {
        type: "Point",
        coordinates: [safeLng, safeLat], // GeoJSON [lng, lat]
        address: address || "",
      },
      category,
      description,
      priority: Number(priority),
      // createdAt auto-set; status & statusColor use defaults
    });

    await newReport.save();

    return res.status(201).json({
      message: "Report saved successfully",
      reportId: newReport._id,
      // Echo back a few UI-friendly fields
      saved: {
        category,
        priority: Number(priority),
        address: address || "",
        date: date || null,
        time: time || null,
      },
    });
  } catch (err) {
    console.error("Error saving report:", err);
    return res.status(500).json({ message: "Server error" });
  }
});

// API to fetch reports from MongoDB
app.get("/getReports", async (req, res) => {
  try {
    const reports = await Report.find(); // Assuming the report collection is called "reports"
    res.status(200).json(reports);
  } catch (err) {
    console.error("Error fetching reports:", err);
    res.status(500).json({ message: "Server error" });
  }
});

app.post("/reports/lookup", async (req, res) => {
  try {
    let { userMobile, pin } = req.body || {};

    // If mobile not provided or empty, try deriving from PIN
    if (!userMobile || String(userMobile).trim() === "") {
      if (pin && String(pin).trim() !== "") {
        const byPin = await User.findOne({ pin: String(pin).trim() }).lean();
        if (byPin && byPin.mobile) {
          userMobile = byPin.mobile;
        }
      }
    }

    // Normalize to +91XXXXXXXXXX
    if (!userMobile || String(userMobile).trim() === "") {
      return res.status(400).json({ message: "userMobile or pin required" });
    }
    const digits = String(userMobile).replace(/\D/g, "");
    const last10 = digits.slice(-10);
    const e164 = `+91${last10}`;

    // Most recent report for that user
    const report = await Report.findOne({ userMobile: e164 })
      .sort({ createdAt: -1 })
      .lean();

    if (!report) {
      return res.status(404).json({ message: "No reports found for this user" });
    }

    // Respond with compact object expected by the app (createdAt as epoch ms)
    return res.status(200).json({
      _id: report._id,
      imageUrl: report.imageUrl || "",
      status: report.status || "pending",
      statusColor: report.statusColor || "#1D79FA",
      description: report.description || "",
      location: {
        address: (report.location && report.location.address) ? report.location.address : "",
      },
      priority: report.priority ?? 3,
      createdAt: report.createdAt ? new Date(report.createdAt).getTime() : Date.now(),
    });
  } catch (err) {
    console.error("Error in /reports/lookup:", err);
    return res.status(500).json({ message: "Server error" });
  }
});

// ✅ Fetch user mobile by PIN
app.post("/getUserMobileByPin", async (req, res) => {
  try {
    const { pin } = req.body;
    if (!pin) {
      return res.status(400).json({ message: "PIN is required" });
    }

    const user = await User.findOne({ pin });

    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    res.status(200).json({ mobile: user.mobile });
  } catch (err) {
    console.error("Error fetching user mobile by PIN:", err);
    res.status(500).json({ message: "Server error" });
  }
});

// ✅ Fetch all reports for a given userMobile
app.post("/getReportsByMobile", async (req, res) => {
  try {
    const { userMobile } = req.body;
    if (!userMobile) {
      return res.status(400).json({ message: "userMobile is required" });
    }
    // Normalize to last 10 digits + '+91'
    const digits = userMobile.replace(/\D/g, "");
    const last10 = digits.slice(-10);
    const e164 = `+91${last10}`;

    const reports = await Report.find({ userMobile: e164 });
    res.status(200).json(reports);
  } catch (err) {
    console.error("Error fetching reports by mobile:", err);
    res.status(500).json({ message: "Server error" });
  }
});

// ✅ Start Server
const PORT = 5000;
app.listen(PORT, "0.0.0.0", () => console.log(`🚀 Server running on port ${PORT}`));
