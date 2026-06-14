// local-db.js
(function() {
  // Seed the mock database with default hosts if it's empty
  if (!localStorage.getItem('vf_hosts')) {
    localStorage.setItem('vf_hosts', JSON.stringify([
      { id: 'h1', name: 'Dr. Alice Smith', department: 'Computer Science', email: 'alice@wmsu.edu.ph' },
      { id: 'h2', name: 'Prof. Bob Jones', department: 'Information Technology', email: 'bob@wmsu.edu.ph' },
      { id: 'h3', name: 'Charlie Davis', department: 'Administration', email: 'charlie@wmsu.edu.ph' }
    ]));
    localStorage.setItem('vf_visitors', JSON.stringify([]));
    localStorage.setItem('vf_appointments', JSON.stringify([]));
    localStorage.setItem('vf_checkins', JSON.stringify([]));
  }

  // Global database object to replace your API calls
  window.db = {
    get: (table) => JSON.parse(localStorage.getItem('vf_' + table) || '[]'),
    set: (table, data) => localStorage.setItem('vf_' + table, JSON.stringify(data)),
    insert: function(table, data) {
      const records = this.get(table);
      const newRecord = { ...data, id: Date.now().toString(), created_at: new Date().toISOString() };
      records.push(newRecord);
      this.set(table, records);
      return newRecord;
    },
    update: function(table, id, updates) {
      const records = this.get(table);
      const idx = records.findIndex(r => r.id === id);
      if (idx > -1) {
        records[idx] = { ...records[idx], ...updates, updated_at: new Date().toISOString() };
        this.set(table, records);
        return records[idx];
      }
      return null;
    }
  };
})();