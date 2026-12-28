package main

import (
	"encoding/csv"
	"fmt"
	"math/rand"
	"os"
	"time"

	"github.com/go-faker/faker/v4"
)

type User struct {
	UserID   int    `faker:"-"`
	Username string `faker:"username"`
	Email    string `faker:"email"`
	Bio      string `faker:"sentence"`
	LastSeen string `faker:"-"`
}

type Chat struct {
	ChatID       int    `faker:"-"`
	Title        string `faker:"-"`
	Description  string `faker:"paragraph"`
	ChatType     string `faker:"-"`
	MembersCount int    `faker:"-"`
}

type Message struct {
	MessageID        int    `faker:"-"`
	TextContent      string `faker:"sentence"`
	IsEdited         bool   `faker:"bool"`
	ViewsCount       int    `faker:"-"`
	IsPinned         bool   `faker:"bool"`
	ReplyToMessageID int    `faker:"-"`
}

type Attachment struct {
	AttachmentID int    `faker:"-"`
	FileName     string `faker:"-"`
	FileType     string `faker:"-"`
	FileSize     int64  `faker:"-"`
	StorageURL   string `faker:"url"`
	MessageID    int    `faker:"-"`
}

type ChatSetting struct {
	SettingID        int    `faker:"-"`
	ChatID           int    `faker:"-"`
	IsHistoryVisible bool   `faker:"bool"`
	WhoCanSend       string `faker:"-"`
	WhoCanAddMembers string `faker:"-"`
}

type Sending struct {
	UserID    int    `faker:"-"`
	ChatID    int    `faker:"-"`
	MessageID int    `faker:"-"`
	SentedAt  string `faker:"-"`
	IsRead    bool   `faker:"bool"`
}

func main() {
	if err := os.MkdirAll("data", 0755); err != nil {
		panic(err)
	}

	generateUsersCSV(1000)
	generateChatsCSV(1000)
	generateMessagesCSV(1000)
	generateAttachmentsCSV(1000)
	generateChatSettingsCSV(1000)
	generateSendingsCSV(1000)

	fmt.Println("Готово! CSV-файлы созданы в папке data.")
}

func writeCSV(filename string, header []string, rows [][]string) {
	file, err := os.Create("data/" + filename)
	if err != nil {
		panic(err)
	}
	defer file.Close()

	writer := csv.NewWriter(file)
	defer writer.Flush()

	writer.Write(header)
	for _, row := range rows {
		writer.Write(row)
	}
}

func generateUsersCSV(count int) {
	header := []string{"user_id", "username", "email", "bio", "last_seen"}
	var rows [][]string

	for i := 1; i <= count; i++ {
		u := User{UserID: i}
		_ = faker.FakeData(&u)
		u.LastSeen = randomDateTime(2026, 2026)

		rows = append(rows, []string{
			fmt.Sprintf("%d", u.UserID),
			u.Username,
			u.Email,
			cleanCSV(u.Bio),
			u.LastSeen,
		})
	}
	writeCSV("users.csv", header, rows)
}

func generateChatsCSV(count int) {
	types := []string{"private", "group", "channel"}
	titles := []string{"Работа", "Друзья", "Новости", "Спорт", "IT", "Семья"}
	header := []string{"chat_id", "title", "description", "chat_type", "members_count"}
	var rows [][]string

	for i := 1; i <= count; i++ {
		c := Chat{
			ChatID:       i,
			Title:        fmt.Sprintf("%s %d", titles[rand.Intn(len(titles))], i),
			ChatType:     types[rand.Intn(len(types))],
			MembersCount: 2 + rand.Intn(500),
		}
		_ = faker.FakeData(&c)

		rows = append(rows, []string{
			fmt.Sprintf("%d", c.ChatID),
			c.Title,
			cleanCSV(c.Description),
			c.ChatType,
			fmt.Sprintf("%d", c.MembersCount),
		})
	}
	writeCSV("chats.csv", header, rows)
}

func generateMessagesCSV(count int) {
	header := []string{"message_id", "text_content", "is_edited", "views_count", "is_pinned", "reply_to_message_id"}
	var rows [][]string

	for i := 1; i <= count; i++ {
		m := Message{MessageID: i}
		_ = faker.FakeData(&m)
		m.ViewsCount = rand.Intn(10000)
		m.ReplyToMessageID = 0
		if i > 10 && rand.Float32() < 0.3 {
			m.ReplyToMessageID = rand.Intn(i-1) + 1
		}

		replyTo := ""
		if m.ReplyToMessageID > 0 {
			replyTo = fmt.Sprintf("%d", m.ReplyToMessageID)
		}

		rows = append(rows, []string{
			fmt.Sprintf("%d", m.MessageID),
			cleanCSV(m.TextContent),
			fmt.Sprintf("%v", m.IsEdited),
			fmt.Sprintf("%d", m.ViewsCount),
			fmt.Sprintf("%v", m.IsPinned),
			replyTo,
		})
	}
	writeCSV("messages.csv", header, rows)
}

func generateAttachmentsCSV(count int) {
	types := []string{"image/png", "video/mp4", "application/pdf", "audio/ogg"}
	header := []string{"attachment_id", "file_name", "file_type", "file_size", "storage_url", "message_id"}
	var rows [][]string

	for i := 1; i <= count; i++ {
		a := Attachment{
			AttachmentID: i,
			FileName:     fmt.Sprintf("file_%d.dat", i),
			FileType:     types[rand.Intn(len(types))],
			FileSize:     int64(1024 * (1 + rand.Intn(10000))),
			MessageID:    1 + rand.Intn(1000),
		}
		_ = faker.FakeData(&a)

		rows = append(rows, []string{
			fmt.Sprintf("%d", a.AttachmentID),
			a.FileName,
			a.FileType,
			fmt.Sprintf("%d", a.FileSize),
			a.StorageURL,
			fmt.Sprintf("%d", a.MessageID),
		})
	}
	writeCSV("attachments.csv", header, rows)
}

func generateChatSettingsCSV(count int) {
	permissions := []string{"all", "admins_only"}
	header := []string{"setting_id", "chat_id", "is_history_visible", "who_can_send", "who_can_add_members"}
	var rows [][]string

	for i := 1; i <= count; i++ {
		s := ChatSetting{
			SettingID:        i,
			ChatID:           i,
			WhoCanSend:       permissions[rand.Intn(len(permissions))],
			WhoCanAddMembers: permissions[rand.Intn(len(permissions))],
		}
		_ = faker.FakeData(&s)

		rows = append(rows, []string{
			fmt.Sprintf("%d", s.SettingID),
			fmt.Sprintf("%d", s.ChatID),
			fmt.Sprintf("%v", s.IsHistoryVisible),
			s.WhoCanSend,
			s.WhoCanAddMembers,
		})
	}
	writeCSV("chat_settings.csv", header, rows)
}

func generateSendingsCSV(count int) {
	header := []string{"user_id", "chat_id", "message_id", "sented_at", "is_read"}
	var rows [][]string

	for i := 1; i <= count; i++ {
		s := Sending{
			UserID:    1 + rand.Intn(1000),
			ChatID:    1 + rand.Intn(1000),
			MessageID: 1 + rand.Intn(1000),
			SentedAt:  randomDateTime(2025, 2026),
		}
		_ = faker.FakeData(&s)

		rows = append(rows, []string{
			fmt.Sprintf("%d", s.UserID),
			fmt.Sprintf("%d", s.ChatID),
			fmt.Sprintf("%d", s.MessageID),
			s.SentedAt,
			fmt.Sprintf("%v", s.IsRead),
		})
	}
	writeCSV("message_sendings.csv", header, rows)
}

func randomDateTime(startYear, endYear int) string {
	start := time.Date(startYear, 1, 1, 0, 0, 0, 0, time.UTC)
	end := time.Date(endYear, 12, 31, 23, 59, 59, 0, time.UTC)
	delta := end.Sub(start)
	return start.Add(time.Duration(rand.Int63n(int64(delta.Seconds()))) * time.Second).Format("2006-01-02 15:04:05")
}

func cleanCSV(s string) string {
	s = replaceAll(s, "\n", " ")
	s = replaceAll(s, "\r", " ")
	s = replaceAll(s, "\"", "'")
	return s
}

func replaceAll(s, old, new string) string {
	result := ""
	for _, char := range s {
		if string(char) == old {
			result += new
		} else {
			result += string(char)
		}
	}
	return result
}
