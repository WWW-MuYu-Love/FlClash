package mitm

import (
	"reflect"
	"testing"
)

func exchangeIDs(page *QueryPage) []int {
	ids := make([]int, 0, len(page.Exchanges))
	for _, exchange := range page.Exchanges {
		ids = append(ids, exchange.ID)
	}
	return ids
}

func TestExchangeStoreQueryPagesNewestFirst(t *testing.T) {
	s := NewExchangeStore(10)
	for _, id := range []int{1, 2, 3, 4, 5} {
		s.add(&Exchange{ID: id, URL: "https://a.test/x"})
	}

	page := s.Query(0, 0, 2, true)
	if got := exchangeIDs(page); !reflect.DeepEqual(got, []int{5, 4}) {
		t.Fatalf("first page = %v, want [5 4]", got)
	}
	if page.Next == nil || *page.Next != 4 {
		t.Fatalf("first page next = %v, want 4", page.Next)
	}
	if page.Oldest != 1 {
		t.Errorf("oldest = %d, want 1", page.Oldest)
	}
	if page.Version != 5 {
		t.Errorf("version = %d, want 5", page.Version)
	}
	if !page.Capturing {
		t.Errorf("capturing = false, want true")
	}

	page = s.Query(*page.Next, 0, 2, true)
	if got := exchangeIDs(page); !reflect.DeepEqual(got, []int{3, 2}) {
		t.Fatalf("second page = %v, want [3 2]", got)
	}
	if page.Next == nil || *page.Next != 2 {
		t.Fatalf("second page next = %v, want 2", page.Next)
	}

	page = s.Query(*page.Next, 0, 2, true)
	if got := exchangeIDs(page); !reflect.DeepEqual(got, []int{1}) {
		t.Fatalf("third page = %v, want [1]", got)
	}
	if page.Next != nil {
		t.Errorf("third page next = %v, want nil", page.Next)
	}
}

func TestExchangeStoreQuerySince(t *testing.T) {
	s := NewExchangeStore(10)
	for _, id := range []int{1, 2, 3} {
		s.add(&Exchange{ID: id, URL: "https://a.test/x"})
	}
	if page := s.Query(0, 3, 10, true); len(page.Exchanges) != 0 {
		t.Fatalf("since current version = %d exchanges, want 0", len(page.Exchanges))
	}
	s.add(&Exchange{ID: 4, URL: "https://example.com/y"})
	page := s.Query(0, 3, 10, true)
	if got := exchangeIDs(page); !reflect.DeepEqual(got, []int{4}) {
		t.Fatalf("since 3 = %v, want [4]", got)
	}
	if page.Version != 4 {
		t.Errorf("version = %d, want 4", page.Version)
	}
}

func TestExchangeStoreQueryOldestMovesOnEviction(t *testing.T) {
	s := NewExchangeStore(3)
	for _, id := range []int{1, 2, 3, 4} {
		s.add(&Exchange{ID: id, URL: "https://a.test/x"})
	}
	page := s.Query(0, 0, 10, true)
	if got := exchangeIDs(page); !reflect.DeepEqual(got, []int{4, 3, 2}) {
		t.Fatalf("exchanges = %v, want [4 3 2]", got)
	}
	if page.Oldest != 2 {
		t.Errorf("oldest = %d, want 2", page.Oldest)
	}
}

func TestExchangeStoreQueryVersionRunsBackwardsOnClear(t *testing.T) {
	s := NewExchangeStore(10)
	for _, id := range []int{1, 2} {
		s.add(&Exchange{ID: id, URL: "https://a.test/x"})
	}
	s.Clear()
	s.add(&Exchange{ID: 3, URL: "https://a.test/x"})
	page := s.Query(0, 0, 10, true)
	if page.Version != 1 {
		t.Errorf("version = %d, want 1", page.Version)
	}
	if got := exchangeIDs(page); !reflect.DeepEqual(got, []int{3}) {
		t.Fatalf("exchanges = %v, want [3]", got)
	}
}

func TestExchangeStoreQuerySummary(t *testing.T) {
	s := NewExchangeStore(10)
	s.add(&Exchange{
		ID:         7,
		URL:        "https://a.test/p?q=1",
		Method:     "GET",
		Status:     404,
		Connection: "connection-1",
		ResponseHeader: map[string][]string{
			"Content-Type": {"text/html"},
		},
		Actions: []Action{{Kind: "url-rewrite", Phase: "request"}},
	})
	page := s.Query(0, 0, 10, true)
	if len(page.Exchanges) != 1 {
		t.Fatalf("exchanges = %d, want 1", len(page.Exchanges))
	}
	summary := page.Exchanges[0]
	if summary.Host != "a.test" {
		t.Errorf("host = %q, want a.test", summary.Host)
	}
	if summary.Path != "/p?q=1" {
		t.Errorf("path = %q, want /p?q=1", summary.Path)
	}
	if summary.StatusClass != "4xx" {
		t.Errorf("status-class = %q, want 4xx", summary.StatusClass)
	}
	if summary.ContentType != "text/html" {
		t.Errorf("content-type = %q, want text/html", summary.ContentType)
	}
	if !summary.Rewritten {
		t.Errorf("rewritten = false, want true")
	}
	if !reflect.DeepEqual(summary.ActionKinds, []string{"url-rewrite"}) {
		t.Errorf("action-kinds = %v, want [url-rewrite]", summary.ActionKinds)
	}
	if summary.ConnectionID != "connection-1" {
		t.Errorf("connection-id = %q, want connection-1", summary.ConnectionID)
	}
}

func TestExchangeStoreQueryLimitDefaults(t *testing.T) {
	s := NewExchangeStore(10)
	s.add(&Exchange{ID: 1, URL: "https://a.test/x"})
	if page := s.Query(0, 0, 0, true); len(page.Exchanges) != 1 {
		t.Errorf("limit 0 = %d exchanges, want 1", len(page.Exchanges))
	}
	if page := s.Query(0, 0, 1000, true); len(page.Exchanges) != 1 {
		t.Errorf("limit 1000 = %d exchanges, want 1", len(page.Exchanges))
	}
}
