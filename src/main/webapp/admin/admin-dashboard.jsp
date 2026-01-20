<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Simple Admin Dashboard (Fixed)</title>
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <style>
    body{font-family:Segoe UI,Roboto,Arial,sans-serif;background:#f6f7fb;margin:0;color:#222}
    .wrap{max-width:980px;margin:20px auto;padding:16px}
    header{display:flex;justify-content:space-between;align-items:center;margin-bottom:14px}
    h1{font-size:20px;margin:0}
    .cols{display:grid;grid-template-columns:1fr 1fr;gap:14px}
    .card{background:#fff;border-radius:8px;padding:12px;box-shadow:0 6px 18px rgba(0,0,0,0.04)}
    label{display:block;font-weight:600;margin-top:8px;font-size:13px}
    input,select,textarea{width:100%;padding:8px;border:1px solid #ddd;border-radius:6px;margin-top:6px;box-sizing:border-box}
    button{padding:8px 12px;border-radius:6px;border:0;background:#007cba;color:#fff;cursor:pointer}
    .muted{color:#666;font-size:13px}
    .list{margin-top:8px;border-top:1px solid #eee}
    .item{display:flex;justify-content:space-between;align-items:center;padding:10px;border-bottom:1px solid #f4f4f4}
    .small-btn{padding:6px 8px;font-size:12px;border-radius:6px;margin-left:6px;cursor:pointer;background:#eee;border:0}
    .btn-green{background:#28a745;color:#fff}
    .btn-red{background:#dc3545;color:#fff}
    .center{padding:18px;text-align:center;color:#777}
    footer{margin-top:14px;text-align:center;color:#777;font-size:13px}
    @media(max-width:720px){ .cols{grid-template-columns:1fr} }
  </style>
</head>
<body>
  <div class="wrap">
    <header>
      <h1>🛠️ Simple Admin Dashboard</h1>
      <div class="muted">Local demo — uses localStorage</div>
    </header>

    <div class="cols">
      <!-- left -->
      <div class="card" id="leftCard">
        <h3 style="margin:0 0 8px 0">Create Exam</h3>
        <label for="examname">Exam name</label>
        <input id="examname" type="text" placeholder="e.g. Java Basics">

        <div style="display:flex;gap:8px;margin-top:8px">
          <div style="flex:1">
            <label for="examquestions">Max Questions</label>
            <input id="examquestions" type="number" value="5" min="1" max="200">
          </div>
          <div style="width:140px">
            <label for="examduration">Duration (min)</label>
            <select id="examduration">
              <option value="15">15</option>
              <option value="30" selected>30</option>
              <option value="45">45</option>
              <option value="60">60</option>
            </select>
          </div>
        </div>

        <div style="margin-top:10px;display:flex;gap:8px">
          <button id="btnCreate">Create Exam</button>
          <button id="btnExport" class="small-btn">Export CSV</button>
        </div>

        <hr style="margin:12px 0">

        <h3 style="margin:0 0 8px 0">Add Question</h3>
        <label for="examselect">Select Exam</label>
        <select id="examselect"><option value="">-- choose exam --</option></select>

        <div id="qpanel" style="display:none;margin-top:10px">
          <label for="qtext">Question</label>
          <textarea id="qtext" rows="2" placeholder="Write question"></textarea>

          <label for="a">Option A</label><input id="a" type="text">
          <label for="b">Option B</label><input id="b" type="text">
          <label for="c">Option C</label><input id="c" type="text">
          <label for="d">Option D</label><input id="d" type="text">
          <label for="correctans">Correct</label>
          <select id="correctans"><option value="0">A</option><option value="1">B</option><option value="2">C</option><option value="3">D</option></select>

          <div style="margin-top:10px">
            <button id="btnAddQ" class="btn-green">Add Question</button>
          </div>
        </div>
      </div>

      <!-- right -->
      <div class="card" id="rightCard">
        <h3 style="margin:0 0 8px 0">Exams</h3>
        <div id="examlist" class="list"><div class="center">No exams yet</div></div>

        <h3 style="margin:12px 0 8px 0">Results</h3>
        <div id="resultlist" class="list"><div class="center">No results yet</div></div>
      </div>
    </div>

    <footer>Replace localStorage with server APIs for production.</footer>
  </div>

<script>
  // Run after DOM ready
  document.addEventListener('DOMContentLoaded', function(){
    try {
      console.log('Dashboard initializing...');
      // Data arrays
      let exams = [];
      let results = [];

      // Elements
      const examName = document.getElementById('examname');
      const examQuestions = document.getElementById('examquestions');
      const examDuration = document.getElementById('examduration');
      const btnCreate = document.getElementById('btnCreate');
      const btnExport = document.getElementById('btnExport');

      const examSelect = document.getElementById('examselect');
      const qpanel = document.getElementById('qpanel');
      const qtext = document.getElementById('qtext');
      const aEl = document.getElementById('a');
      const bEl = document.getElementById('b');
      const cEl = document.getElementById('c');
      const dEl = document.getElementById('d');
      const correctEl = document.getElementById('correctans');
      const btnAddQ = document.getElementById('btnAddQ');

      const examList = document.getElementById('examlist');
      const resultList = document.getElementById('resultlist');

      // Helpers
      function idNow(){ return Date.now() + Math.floor(Math.random()*1000); }
      function save(){ try { localStorage.setItem('exams', JSON.stringify(exams)); localStorage.setItem('results', JSON.stringify(results)); } catch(e){ console.error('save failed', e); } }
      function load(){ try { exams = JSON.parse(localStorage.getItem('exams')) || []; results = JSON.parse(localStorage.getItem('results')) || []; } catch(e){ exams=[]; results=[]; } }
      function esc(s){ return String(s||'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }

      // Render functions
      function renderExamSelect(){
        examSelect.innerHTML = '<option value="">-- choose exam --</option>';
        exams.forEach(e => {
          const opt = document.createElement('option');
          opt.value = e.id;
          opt.textContent = e.name + ' (' + e.questions.length + '/' + e.maxQuestions + ')';
          examSelect.appendChild(opt);
        });
      }

      function renderExams(){
        examList.innerHTML = '';
        if(exams.length === 0){
          examList.innerHTML = '<div class="center">No exams yet</div>';
          return;
        }
        exams.forEach(e => {
          const div = document.createElement('div');
          div.className = 'item';
          const left = document.createElement('div');
          left.innerHTML = '<div style="font-weight:700">' + esc(e.name) + '</div><div class="muted">' + e.questions.length + '/' + e.maxQuestions + ' Q • ' + e.duration + ' min</div>';
          const right = document.createElement('div');

          const viewBtn = document.createElement('button');
          viewBtn.className = 'small-btn';
          viewBtn.innerText = 'View Qs';
          viewBtn.onclick = function(){ viewQuestions(e.id); };

          const pubBtn = document.createElement('button');
          pubBtn.className = 'small-btn';
          pubBtn.style.background = e.published ? '#6c757d' : '#28a745';
          pubBtn.style.color = '#fff';
          pubBtn.innerText = e.published ? 'Unpublish' : 'Publish';
          pubBtn.onclick = function(){ togglePublish(e.id); };

          const delBtn = document.createElement('button');
          delBtn.className = 'small-btn btn-red';
          delBtn.innerText = 'Delete';
          delBtn.onclick = function(){ deleteExam(e.id); };

          right.appendChild(viewBtn);
          right.appendChild(pubBtn);
          right.appendChild(delBtn);

          div.appendChild(left);
          div.appendChild(right);
          examList.appendChild(div);
        });
      }

      function renderResults(){
        resultList.innerHTML = '';
        if(results.length === 0){
          resultList.innerHTML = '<div class="center">No results yet</div>';
          return;
        }
        results.forEach(r => {
          const div = document.createElement('div');
          div.className = 'item';
          div.innerHTML = '<div><strong>' + esc(r.exam) + '</strong><div class="muted">' + esc(r.date) + '</div></div><div>' + esc(r.score) + '</div>';
          resultList.appendChild(div);
        });
      }

      // Actions
      btnCreate.addEventListener('click', function(){
        const name = examName.value.trim();
        if(!name){ alert('Enter exam name'); return; }
        const maxQ = parseInt(examQuestions.value,10) || 5;
        const dur = parseInt(examDuration.value,10) || 30;
        const obj = { id: idNow(), name: name, maxQuestions: maxQ, duration: dur, questions: [], published:false };
        exams.push(obj);
        save(); renderExams(); renderExamSelect();
        examName.value='';
        alert('Exam created');
      });

      examSelect.addEventListener('change', function(){
        const val = this.value;
        if(!val){ qpanel.style.display='none'; return; }
        qpanel.style.display='block';
      });

      btnAddQ.addEventListener('click', function(){
        const id = parseInt(examSelect.value || '0', 10);
        if(!id){ alert('Select an exam'); return; }
        const ex = exams.find(x => x.id === id);
        if(!ex){ alert('Exam not found'); return; }
        const text = qtext.value.trim();
        const a = aEl.value.trim(), b = bEl.value.trim(), c = cEl.value.trim(), d = dEl.value.trim();
        const correct = parseInt(correctEl.value || '0', 10);
        if(!text || !a || !b || !c || !d){ alert('Fill all fields'); return; }
        ex.questions.push({ id: idNow(), text:text, options:[a,b,c,d], correct:correct });
        save(); renderExams(); renderExamSelect();
        qtext.value=''; aEl.value=''; bEl.value=''; cEl.value=''; dEl.value='';
        alert('Question added');
      });

      function togglePublish(id){
        const ex = exams.find(x => x.id === id);
        if(!ex) return alert('Exam not found');
        ex.published = !ex.published;
        save(); renderExams(); renderExamSelect();
      }

      function deleteExam(id){
        const ex = exams.find(x => x.id === id);
        if(!ex) return;
        if(!confirm('Delete "' + ex.name + '"?')) return;
        exams = exams.filter(x => x.id !== id);
        save(); renderExams(); renderExamSelect();
      }

      function viewQuestions(id){
        const ex = exams.find(x => x.id === id);
        if(!ex) return;
        if(ex.questions.length === 0){ alert('No questions yet for ' + ex.name); return; }
        let s = 'Questions for: ' + ex.name + '\\n\\n';
        ex.questions.forEach((q,i) => {
          s += (i+1) + '. ' + q.text + '\\n';
          q.options.forEach((op,j) => s += '   ' + String.fromCharCode(65+j) + ') ' + op + (q.correct===j ? ' [✓]' : '') + '\\n');
          s += '\\n';
        });
        alert(s);
      }

      btnExport.addEventListener('click', function(){
        if(exams.length === 0){ alert('No exams'); return; }
        let csv = 'id,name,maxQuestions,duration,published\\n';
        csv += exams.map(e => [e.id, '"' + e.name.replace(/"/g,'""') + '"', e.maxQuestions, e.duration, e.published].join(',')).join('\\n');
        const blob = new Blob([csv], { type: 'text/csv' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url; a.download = 'exams.csv'; document.body.appendChild(a); a.click(); a.remove(); URL.revokeObjectURL(url);
      });

      // initial load
      load();
      renderExamSelect();
      renderExams();
      renderResults();

      console.log('Dashboard ready');

    } catch (err) {
      console.error('Initialization error', err);
      alert('Initialization error — check console');
    }
  });
</script>
</body>
</html>
