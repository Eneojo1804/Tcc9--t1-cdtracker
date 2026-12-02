'use client';

import React, { useState } from 'react';

const Dashboard = () => {
  // Sample state for tracking items/tasks
  const [items, setItems] = useState([
    { id: 1, title: 'Initialize Next.js Project', status: 'Completed', date: '2026-11-26' },
    { id: 2, title: 'Install Dependencies', status: 'Completed', date: '2026-11-27' },
    { id: 3, title: 'Build Dashboard UI', status: 'In Progress', date: '2026-11-27' },
  ]);
  const [newTitle, setNewTitle] = useState('');

  const handleAddItem = (e) => {
    e.preventDefault();
    if (!newTitle.trim()) return;

    const newItem = {
      id: Date.now(),
      title: newTitle,
      status: 'In Progress',
      date: new Date().toISOString().split('T')[0],
    };

    setItems([newItem, ...items]);
    setNewTitle('');
  };

  const toggleStatus = (id) => {
    setItems(
      items.map((item) =>
        item.id === id
          ? { ...item, status: item.status === 'Completed' ? 'In Progress' : 'Completed' }
          : item
      )
    );
  };

  const completedCount = items.filter((item) => item.status === 'Completed').length;

  return (
    <div className="min-h-screen bg-gray-900 text-white p-6">
      <div className="max-w-4xl mx-auto space-y-6">
        
        {/* Header */}
        <div className="flex justify-between items-center border-b border-gray-800 pb-4">
          <div>
            <h1 className="text-3xl font-bold tracking-tight">CD Tracker Dashboard</h1>
            <p className="text-gray-400 text-sm">Project: tc9-t1-cdtracker</p>
          </div>
          <span className="bg-blue-600 text-xs font-semibold px-3 py-1 rounded-full">
            Active
          </span>
        </div>

        {/* Summary Cards */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div className="bg-gray-800 p-4 rounded-xl border border-gray-700">
            <p className="text-gray-400 text-sm">Total Tracked</p>
            <p className="text-2xl font-bold mt-1">{items.length}</p>
          </div>
          <div className="bg-gray-800 p-4 rounded-xl border border-gray-700">
            <p className="text-gray-400 text-sm">Completed</p>
            <p className="text-2xl font-bold text-green-400 mt-1">{completedCount}</p>
          </div>
          <div className="bg-gray-800 p-4 rounded-xl border border-gray-700">
            <p className="text-gray-400 text-sm">In Progress</p>
            <p className="text-2xl font-bold text-yellow-400 mt-1">
              {items.length - completedCount}
            </p>
          </div>
        </div>

        {/* Add New Entry Form */}
        <form onSubmit={handleAddItem} className="flex gap-2">
          <input
            type="text"
            value={newTitle}
            onChange={(e) => setNewTitle(e.target.value)}
            placeholder="Add a new item to track..."
            className="flex-1 bg-gray-800 border border-gray-700 rounded-lg px-4 py-2 text-white focus:outline-none focus:border-blue-500"
          />
          <button
            type="submit"
            className="bg-blue-600 hover:bg-blue-500 px-5 py-2 rounded-lg font-medium transition"
          >
            Add
          </button>
        </form>

        {/* Tracker List */}
        <div className="bg-gray-800 rounded-xl border border-gray-700 overflow-hidden">
          <div className="p-4 border-b border-gray-700 font-semibold">
            Recent Entries
          </div>
          <ul className="divide-y divide-gray-700">
            {items.map((item) => (
              <li
                key={item.id}
                className="p-4 flex items-center justify-between hover:bg-gray-750 transition"
              >
                <div>
                  <p className={`font-medium ${item.status === 'Completed' ? 'line-through text-gray-500' : ''}`}>
                    {item.title}
                  </p>
                  <p className="text-xs text-gray-400">{item.date}</p>
                </div>
                <button
                  onClick={() => toggleStatus(item.id)}
                  className={`text-xs px-3 py-1 rounded-full font-medium ${
                    item.status === 'Completed'
                      ? 'bg-green-900/50 text-green-400 border border-green-700'
                      : 'bg-yellow-900/50 text-yellow-400 border border-yellow-700'
                  }`}
                >
                  {item.status}
                </button>
              </li>
            ))}
          </ul>
        </div>

      </div>
    </div>
  );
};

export default Dashboard;
