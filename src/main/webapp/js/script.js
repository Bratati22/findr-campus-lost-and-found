
const USERS_KEY = "campusfind_users";
const CURRENT_USER_KEY = "campusfind_current_user";
const REPORTS_KEY = "campusfind_reports";

function getUsers() {
    return JSON.parse(localStorage.getItem(USERS_KEY) || "[]");
}

function getReports() {
    return JSON.parse(localStorage.getItem(REPORTS_KEY) || "[]");
}

function getCurrentUser() {
    return JSON.parse(localStorage.getItem(CURRENT_USER_KEY) || "null");
}

function showMessage(id, message, type = "error") {
    const element = document.getElementById(id);
    if (!element) return;
    element.textContent = message;
    element.className = "message " + type;
}

function registerUser(event) {
    event.preventDefault();

    const name = document.getElementById("name").value.trim();
    const email = document.getElementById("email").value.trim().toLowerCase();
    const phone = document.getElementById("phone").value.trim();
    const password = document.getElementById("password").value;
    const confirm = document.getElementById("confirmPassword").value;

    if (password !== confirm) {
        showMessage("formMessage", "Passwords do not match.");
        return;
    }

    const users = getUsers();

    if (users.some(user => user.email === email)) {
        showMessage("formMessage", "This email is already registered.");
        return;
    }

    users.push({ name, email, phone, password });

    localStorage.setItem(USERS_KEY, JSON.stringify(users));

    showMessage("formMessage", "Registration successful! Redirecting...", "success");

    setTimeout(() => {
        window.location.href = "login.jsp";
    }, 900);
}

function loginUser(event) {
    event.preventDefault();

    const email = document.getElementById("email").value.trim().toLowerCase();
    const password = document.getElementById("password").value;

    const user = getUsers().find(
        item => item.email === email && item.password === password
    );

    if (!user) {
        showMessage("formMessage", "Invalid email or password. Please register first.");
        return;
    }

    localStorage.setItem(CURRENT_USER_KEY, JSON.stringify({
        name: user.name,
        email: user.email,
        phone: user.phone
    }));

    window.location.href = "dashboard.jsp";
}

function logoutUser() {
    localStorage.removeItem(CURRENT_USER_KEY);
    window.location.href = "index.jsp";
}

function requireLogin() {
    const user = getCurrentUser();

    if (!user) {
        window.location.href = "login.jsp";
        return null;
    }

    return user;
}

function loadDashboard() {
    const user = requireLogin();
    if (!user) return;

    const nameElement = document.getElementById("welcomeName");
    if (nameElement) nameElement.textContent = user.name;

    const reports = getReports();
    const myReports = reports.filter(r => r.email === user.email);

    document.getElementById("totalReports").textContent = reports.length;
    document.getElementById("myReports").textContent = myReports.length;
    document.getElementById("foundReports").textContent =
        reports.filter(r => r.type === "found").length;

    renderItems(myReports, "myReportsList");
}

function previewImage(event) {
    const file = event.target.files[0];
    const preview = document.getElementById("imagePreview");

    if (!file || !preview) return;

    if (!file.type.startsWith("image/")) {
        showMessage("formMessage", "Please select an image file.");
        event.target.value = "";
        return;
    }

    if (file.size > 1024 * 1024) {
        showMessage("formMessage", "Please select an image smaller than 1 MB.");
        event.target.value = "";
        return;
    }

    const reader = new FileReader();

    reader.onload = function(e) {
        preview.src = e.target.result;
        preview.style.display = "block";
    };

    reader.readAsDataURL(file);
}

function submitReport(event) {
    event.preventDefault();

    const user = requireLogin();
    if (!user) return;

    const fileInput = document.getElementById("itemImage");
    const file = fileInput.files[0];

    const saveReport = (image) => {
        const report = {
            id: Date.now(),
            type: document.getElementById("itemType").value,
            title: document.getElementById("itemName").value.trim(),
            category: document.getElementById("category").value,
            description: document.getElementById("description").value.trim(),
            location: document.getElementById("location").value.trim(),
            date: document.getElementById("itemDate").value,
            contact: document.getElementById("contact").value.trim(),
            image: image || "",
            email: user.email,
            reporter: user.name,
            status: "Active"
        };

        const reports = getReports();
        reports.unshift(report);

        try {
            localStorage.setItem(REPORTS_KEY, JSON.stringify(reports));
            showMessage("formMessage", "Your item has been reported successfully!", "success");

            event.target.reset();

            const preview = document.getElementById("imagePreview");
            if (preview) {
                preview.style.display = "none";
                preview.src = "";
            }

            setTimeout(() => {
                window.location.href = "dashboard.jsp";
            }, 1000);
        } catch (error) {
            showMessage("formMessage", "Storage is full. Please use a smaller image.");
        }
    };

    if (file) {
        if (file.size > 1024 * 1024) {
            showMessage("formMessage", "Image must be smaller than 1 MB.");
            return;
        }

        const reader = new FileReader();
        reader.onload = e => saveReport(e.target.result);
        reader.readAsDataURL(file);
    } else {
        saveReport("");
    }
}

function renderItems(items, containerId) {
    const container = document.getElementById(containerId);
    if (!container) return;

    if (items.length === 0) {
        container.innerHTML = `
            <div class="empty-state">
                <h3>No items found</h3>
                <p>There are no reports to display yet.</p>
            </div>`;
        return;
    }

    container.innerHTML = items.map(item => `
        <div class="item-card">
            <img src="${item.image || 'https://placehold.co/600x400/f3efdf/343d2c?text=No+Image'}"
                 alt="Item image">
            <div class="item-content">
                <span class="tag">${escapeHTML(item.type.toUpperCase())}</span>
                <h3>${escapeHTML(item.title)}</h3>
                <p><strong>Category:</strong> ${escapeHTML(item.category)}</p>
                <p><strong>Location:</strong> ${escapeHTML(item.location)}</p>
                <p><strong>Date:</strong> ${escapeHTML(item.date)}</p>
                <p>${escapeHTML(item.description)}</p>
                <p><strong>Contact:</strong> ${escapeHTML(item.contact)}</p>
                <p><strong>Reported by:</strong> ${escapeHTML(item.reporter)}</p>
            </div>
        </div>
    `).join("");
}

function escapeHTML(value) {
    return String(value ?? "").replace(/[&<>"']/g, char => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[char]);
}

function loadAllItems() {
    const reports = getReports();
    renderItems(reports, "itemsList");

    const search = document.getElementById("searchItems");
    const filter = document.getElementById("filterType");

    function applyFilters() {
        const query = search.value.toLowerCase();
        const type = filter.value;

        const filtered = reports.filter(item => {
            const matchesQuery =
                item.title.toLowerCase().includes(query) ||
                item.location.toLowerCase().includes(query) ||
                item.category.toLowerCase().includes(query);

            const matchesType = type === "all" || item.type === type;

            return matchesQuery && matchesType;
        });

        renderItems(filtered, "itemsList");
    }

    search.addEventListener("input", applyFilters);
    filter.addEventListener("change", applyFilters);
}

document.addEventListener("DOMContentLoaded", () => {
    const registerForm = document.getElementById("registerForm");
    if (registerForm) registerForm.addEventListener("submit", registerUser);

    const loginForm = document.getElementById("loginForm");
    if (loginForm) loginForm.addEventListener("submit", loginUser);

    const reportForm = document.getElementById("reportForm");
    if (reportForm) reportForm.addEventListener("submit", submitReport);

    const imageInput = document.getElementById("itemImage");
    if (imageInput) imageInput.addEventListener("change", previewImage);

    if (document.getElementById("totalReports")) loadDashboard();
    if (document.getElementById("itemsList")) loadAllItems();

    const user = getCurrentUser();
    document.querySelectorAll(".user-name").forEach(el => {
        el.textContent = user ? user.name : "Guest";
    });
});
