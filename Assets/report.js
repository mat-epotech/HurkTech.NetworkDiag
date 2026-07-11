/******************************************************************************
 HurkTech.NetworkDiag
 File      : report.js
 Version   : 1.00
 Developer : Mat Banke
******************************************************************************/

"use strict";

document.addEventListener("DOMContentLoaded", function () {

    initializeSearch();

    initializeToolbar();

    initializeStatus();

});

function initializeToolbar() {

    const header = document.querySelector(".header");

    if (!header)
        return;

    const toolbar = document.createElement("div");
    toolbar.style.marginTop = "20px";

    toolbar.innerHTML = `
        <button onclick="expandAll()">Expand All</button>
        <button onclick="collapseAll()">Collapse All</button>
        <button onclick="window.print()">Print Report</button>
        <button onclick="copyReport()">Copy Report</button>
    `;

    header.appendChild(toolbar);

}

function initializeSearch() {

    const header = document.querySelector(".header");

    if (!header)
        return;

    const search = document.createElement("input");

    search.type = "text";
    search.placeholder = "Search report...";
    search.className = "searchBox";

    search.onkeyup = function () {

        filterSections(this.value);

    };

    header.appendChild(search);

}

function filterSections(text) {

    text = text.toLowerCase();

    document.querySelectorAll("details").forEach(function (section) {

        if (section.innerText.toLowerCase().indexOf(text) >= 0)
            section.style.display = "";
        else
            section.style.display = "none";

    });

}

function expandAll() {

    document.querySelectorAll("details").forEach(function (section) {

        section.open = true;

    });

}

function collapseAll() {

    document.querySelectorAll("details").forEach(function (section) {

        section.open = false;

    });

}

function copyReport() {

    navigator.clipboard.writeText(document.body.innerText);

    alert("Report copied to clipboard.");

}

function initializeStatus() {

    document.querySelectorAll(".big").forEach(function (item) {

        const value = item.innerText.toLowerCase();

        if (value.includes("offline"))
            item.style.color = "#ff6666";

        if (value.includes("failed"))
            item.style.color = "#ff6666";

        if (value.includes("connected"))
            item.style.color = "#66ff99";

        if (value.includes("working"))
            item.style.color = "#66ff99";

        if (value.includes("reachable"))
            item.style.color = "#66ff99";

    });

}

function exportSection(id) {

    const section = document.getElementById(id);

    if (!section)
        return;

    const blob = new Blob(
        [section.innerText],
        {
            type: "text/plain"
        });

    const link = document.createElement("a");

    link.href = URL.createObjectURL(blob);

    link.download = id + ".txt";

    document.body.appendChild(link);

    link.click();

    document.body.removeChild(link);

}

function scrollTopSmooth() {

    window.scrollTo({

        top: 0,

        behavior: "smooth"

    });

}

window.addEventListener("scroll", function () {

    let button = document.getElementById("scrollTopButton");

    if (!button) {

        button = document.createElement("button");

        button.id = "scrollTopButton";

        button.innerHTML = "▲";

        button.style.position = "fixed";
        button.style.bottom = "20px";
        button.style.right = "20px";
        button.style.display = "none";
        button.style.zIndex = "9999";

        button.onclick = scrollTopSmooth;

        document.body.appendChild(button);

    }

    if (window.scrollY > 300)
        button.style.display = "block";
    else
        button.style.display = "none";

});

console.log("HurkTech.NetworkDiag report.js loaded.");