
import 'package:card_reader/animation/fade_animation.dart';
import 'package:card_reader/utils/month_year_picker.dart';
import 'package:card_reader/widget/creadit_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-digit characters
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    
    // Limit to 16 digits
    if (digits.length > 16) return oldValue;

    // Format with spaces every 4 digits
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      if ((i + 1) % 4 == 0 && i + 1 != digits.length) {
        buffer.write(' ');
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class ResultPage extends StatefulWidget {
  final String cardNumber;
  final String expiryDate;

  const ResultPage({
    super.key,
    required this.cardNumber,
    required this.expiryDate,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late String cardNumber;
  late String expiryDate;
  late TextEditingController _cardController;
  late TextEditingController _expiryController;

  static const int animateDelay = 450;

  @override
  void initState() {
    super.initState();
    
    debugPrint("ResultPage initState - Widget Card: ${widget.cardNumber}, Widget Expiry: ${widget.expiryDate}");
    
    // Use the original formatted card number (16 digits with spaces)
    cardNumber = widget.cardNumber;
    expiryDate = widget.expiryDate;
    _cardController = TextEditingController(text: cardNumber);
    _expiryController = TextEditingController(text: expiryDate);
    
    debugPrint("ResultPage initialized - Local Card: $cardNumber, Local Expiry: $expiryDate");
    debugPrint("ResultPage initialized - Card Controller: ${_cardController.text}, Expiry Controller: ${_expiryController.text}");
  }

  @override
  void dispose() {
    _cardController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  void onTapExpiryDate() async {
    final result = await showExpiryPicker(context, expiryDate);
    if (result != null) {
      setState(() {
        expiryDate = result;
        _expiryController.text = result;
      });
    }
  }

  void onCardNumberChanged(String value) {
    setState(() {
      cardNumber = value;
    });
  }

  void onExpiryDateChanged(String value) {
    setState(() {
      expiryDate = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 5),
              FadeAnimation(
                delay: const Duration(milliseconds: 0),
                child: Hero(
                  tag: 'scanner',
                  child: Material(
                    type: MaterialType.transparency,
                    child: CreditCardWidget(
                      cardNumber: cardNumber, // Use masked number for card display
                      expiryDate: expiryDate,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              FadeAnimation(
                delay: const Duration(milliseconds: animateDelay),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Card Number",
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _cardController,
                      onChanged: onCardNumberChanged,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(19), // 16 digits + 3 spaces
                        _CardNumberFormatter(),
                      ],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        hintText: "XXXX XXXX XXXX XXXX",
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              FadeAnimation(
                delay: const Duration(milliseconds: animateDelay + 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Expiry Date",
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      readOnly: true,
                      onTap: onTapExpiryDate,
                      controller: _expiryController,
                      onChanged: onExpiryDateChanged,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        hintText: "MM/YY",
                        suffixIcon: const Icon(Icons.calendar_month),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),

              FadeAnimation(
                delay: const Duration(milliseconds: animateDelay + 100),
                child: ElevatedButton(onPressed: () {}, child: Text("Submit")),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
