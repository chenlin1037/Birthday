//
// EnhancedSearchView.swift
// Birthday
//
// Created by luckly on 2025/09/23.
//

import SwiftUI

struct EnhancedSearchView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @EnvironmentObject var store: EventStore
    @StateObject private var searchManager = SearchManager.shared
    
    @State private var showAddEventView = false
    @State private var selectedDate = Date()
    @State private var showSearchSuggestions = false
    
    private var filteredEvents: [BirthdayEventModel] {
        searchManager.searchEvents(store.events, query: searchManager.searchQuery)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            searchSection
            if !store.events.isEmpty {
                filterTagsSection
            }
            contentSection
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showAddEventView) {
            AddEventView(store: store, showAddEventView: $showAddEventView, selectedDate: $selectedDate)
                .presentationDetents([.medium])
        }
    }
    
    private var searchSection: some View {
        VStack(spacing: adaptiveManager.spacing(12)) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: adaptiveManager.fontSize(16)))
                
                TextField("搜索姓名、拼音或备注", text: $searchManager.searchQuery)
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .textFieldStyle(PlainTextFieldStyle())
                    .onSubmit {
                        searchManager.performSearch(with: searchManager.searchQuery)
                    }
                
                if !searchManager.searchQuery.isEmpty {
                    Button(action: {
                        searchManager.clearSearch()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: adaptiveManager.fontSize(16)))
                    }
                }
            }
            .padding(.horizontal, adaptiveManager.spacing(12))
            .padding(.vertical, adaptiveManager.spacing(10))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(10))
                    .fill(Color(.secondarySystemGroupedBackground))
            )
            
            if !searchManager.searchQuery.isEmpty {
                HStack {
                    Text("找到 \(filteredEvents.count) 个结果")
                        .font(.system(size: adaptiveManager.fontSize(14)))
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .padding(.horizontal, adaptiveManager.spacing(16))
        .padding(.top, adaptiveManager.spacing(8))
    }
    
    private var filterTagsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: adaptiveManager.spacing(12)) {
                ForEach(SearchManager.SearchFilter.allCases, id: \.self) { filter in
                    filterTag(filter)
                }
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
        }
        .padding(.vertical, adaptiveManager.spacing(8))
    }
    
    private func filterTag(_ filter: SearchManager.SearchFilter) -> some View {
        let isSelected = searchManager.selectedFilter == filter
        
        return Button(action: {
            searchManager.selectedFilter = filter
        }) {
            HStack(spacing: adaptiveManager.spacing(6)) {
                Image(systemName: filter.icon)
                    .font(.system(size: adaptiveManager.fontSize(12)))
                Text(filter.rawValue)
                    .font(.system(size: adaptiveManager.fontSize(14)))
            }
            .padding(.horizontal, adaptiveManager.spacing(12))
            .padding(.vertical, adaptiveManager.spacing(8))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(20))
                    .fill(isSelected ? Color.blue : Color(.secondarySystemGroupedBackground))
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
    }
    
    @ViewBuilder
    private var contentSection: some View {
        if store.events.isEmpty {
            emptyStateView
        } else if filteredEvents.isEmpty {
            noResultsView
        } else {
            eventsList
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: adaptiveManager.fontSize(28)))
                .foregroundStyle(.tertiary)
            
            Text("home.empty.title")
                .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                .foregroundStyle(.secondary)
            
            Button("添加生日") {
                showAddEventView = true
            }
            .padding(.horizontal, adaptiveManager.spacing(12))
            .padding(.vertical, adaptiveManager.spacing(6))
            .background(Color.blue.opacity(0.1))
            .foregroundStyle(Color.blue)
            .cornerRadius(adaptiveManager.cornerRadius(12))
        }
        .padding(.vertical, adaptiveManager.spacing(32))
    }
    
    private var eventsList: some View {
        ScrollView {
            LazyVStack(spacing: adaptiveManager.spacing(12)) {
                ForEach(filteredEvents) { event in
                    EventRowView(
                        event: event,
                        onSave: { updatedEvent in
                            store.updateEvent(updatedEvent)
                        },
                        onDelete: { eventToDelete in
                            _ = store.deleteEvent(by: eventToDelete.id)
                        }
                    )
                }
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.vertical, adaptiveManager.spacing(16))
        }
    }
    
    private var noResultsView: some View {
        VStack(spacing: adaptiveManager.spacing(20)) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: adaptiveManager.fontSize(32)))
                .foregroundColor(.blue)
            
            Text("未找到匹配结果")
                .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
            
            Button("清除搜索") {
                searchManager.clearSearch()
            }
            .foregroundColor(.blue)
        }
        .padding(.vertical, adaptiveManager.spacing(32))
    }
}
