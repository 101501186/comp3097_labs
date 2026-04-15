import 'package:flutter/material.dart';

void main() {
  runApp(const CurrencyConverterApp());
}

class CurrencyConverterApp extends StatelessWidget {
  const CurrencyConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'USD CAD Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CurrencyInputScreen(),
    );
  }
}

class CurrencyInputScreen extends StatefulWidget {
  const CurrencyInputScreen({super.key});

  @override
  State<CurrencyInputScreen> createState() => _CurrencyInputScreenState();
}

class _CurrencyInputScreenState extends State<CurrencyInputScreen> {
  static const double exchangeRate = 1.35;

  final TextEditingController usdController = TextEditingController();
  final TextEditingController cadController = TextEditingController();

  String errorMessage = '';
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    usdController.text = '1.00';
    _updateFromUsd();
  }

  @override
  void dispose() {
    usdController.dispose();
    cadController.dispose();
    super.dispose();
  }

  void _updateFromUsd() {
    if (isUpdating) {
      return;
    }

    final String usdText = usdController.text.trim();

    if (usdText.isEmpty) {
      setState(() {
        errorMessage = 'Please enter a USD amount.';
        cadController.text = '';
      });
      return;
    }

    final double? usdValue = double.tryParse(usdText);
    if (usdValue == null) {
      setState(() {
        errorMessage = 'USD must be a numeric value.';
        cadController.text = '';
      });
      return;
    }

    final double cadValue = usdValue * exchangeRate;
    isUpdating = true;
    cadController.text = cadValue.toStringAsFixed(2);
    isUpdating = false;

    setState(() {
      errorMessage = '';
    });
  }

  void _updateFromCad() {
    if (isUpdating) {
      return;
    }

    final String cadText = cadController.text.trim();

    if (cadText.isEmpty) {
      setState(() {
        errorMessage = 'Please enter a CAD amount.';
        usdController.text = '';
      });
      return;
    }

    final double? cadValue = double.tryParse(cadText);
    if (cadValue == null) {
      setState(() {
        errorMessage = 'CAD must be a numeric value.';
        usdController.text = '';
      });
      return;
    }

    final double usdValue = cadValue / exchangeRate;
    isUpdating = true;
    usdController.text = usdValue.toStringAsFixed(2);
    isUpdating = false;

    setState(() {
      errorMessage = '';
    });
  }

  void _goToSummary() {
    final String usdText = usdController.text.trim();
    final String cadText = cadController.text.trim();
    final double? usdValue = double.tryParse(usdText);
    final double? cadValue = double.tryParse(cadText);

    if (usdText.isEmpty || cadText.isEmpty || usdValue == null || cadValue == null) {
      setState(() {
        errorMessage = 'Please enter valid numeric values before continuing.';
      });
      return;
    }

    setState(() {
      errorMessage = '';
    });

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ConversionSummaryScreen(
          usdAmount: usdValue,
          cadAmount: cadValue,
          exchangeRate: exchangeRate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Input'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Enter an amount in either field and the other value updates automatically.',
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: usdController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'USD',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _updateFromUsd(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: cadController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'CAD',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _updateFromCad(),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _goToSummary,
              child: const Text('Go to Summary'),
            ),
            const SizedBox(height: 12),
            Text(
              'Exchange Rate: 1 USD = ${exchangeRate.toStringAsFixed(2)} CAD',
            ),
          ],
        ),
      ),
    );
  }
}

class ConversionSummaryScreen extends StatelessWidget {
  const ConversionSummaryScreen({
    super.key,
    required this.usdAmount,
    required this.cadAmount,
    required this.exchangeRate,
  });

  final double usdAmount;
  final double cadAmount;
  final double exchangeRate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversion Summary'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('USD Amount: ${usdAmount.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    Text('CAD Amount: ${cadAmount.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    Text(
                      'Exchange Rate Used: 1 USD = ${exchangeRate.toStringAsFixed(2)} CAD',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Return to Input Screen'),
            ),
          ],
        ),
      ),
    );
  }
}
