import java.util.HashMap;
import java.util.Map;

public class Main {

    // In-Memory Repository - veriler RAM'de tutuluyor
    static Map<String, Double> accounts = new HashMap<>();

    // 1. Hesap Aç
    static void createAccount(String name) {
        if (accounts.containsKey(name)) {
            System.out.println("Bu hesap zaten mevcut: " + name);
        } else {
            accounts.put(name, 0.0);
            System.out.println("Hesap oluşturuldu: " + name);
        }
    }

    // 2. Para Yatır
    static void deposit(String name, double amount) {
        if (!accounts.containsKey(name)) {
            System.out.println("Hesap bulunamadı: " + name);
            return;
        }
        accounts.put(name, accounts.get(name) + amount);
        System.out.println(name + " hesabına " + amount + " TL yatırıldı.");
    }

    // 3. Para Çek
    static void withdraw(String name, double amount) {
        if (!accounts.containsKey(name)) {
            System.out.println("Hesap bulunamadı: " + name);
            return;
        }
        if (accounts.get(name) < amount) {
            System.out.println("Yetersiz bakiye!");
            return;
        }
        accounts.put(name, accounts.get(name) - amount);
        System.out.println(name + " hesabından " + amount + " TL çekildi.");
    }

    // 4. Bakiye Sorgula
    static void getBalance(String name) {
        if (!accounts.containsKey(name)) {
            System.out.println("Hesap bulunamadı: " + name);
            return;
        }
        System.out.println(name + " bakiyesi: " + accounts.get(name) + " TL");
    }

    // Simülasyon
    public static void main(String[] args) {
        createAccount("Yusuf");
        createAccount("Ayşe");

        deposit("Yusuf", 1000);
        deposit("Ayse", 500);

        withdraw("Yusuf", 300);
        withdraw("Ayse", 700); // Yetersiz bakiye testi

        getBalance("Yusuf");
        getBalance("Ayse");
    }
}